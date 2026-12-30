-- The look of each character: the person, the body and the clothes.
--
-- zex_character makes the looks and puts them on, but it only keeps one for each player, in its table zex_character. Here,
-- the table ascend_looks has one for each character. The one marked "active" is the one zex_character has now: its look is
-- read there, and copied back here before another character takes its place.

-- Who stands there while a player has no look yet. Nothing of it is ever kept.
local NOBODY = {
    [0] = json.encode({ model = '0x0520920FDF951443', outfit = '', body = {}, nobody = true }),
    [1] = json.encode({ model = '0xE51C07D47574E857', outfit = '', body = {}, nobody = true }),
}

local isReady = false

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS ascend_looks (
        citizenid VARCHAR(50) NOT NULL PRIMARY KEY,
        license VARCHAR(255) NOT NULL,
        skin LONGTEXT NULL,
        active TINYINT NOT NULL DEFAULT 0
    ) DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci]])

    -- zex_character makes its table by itself, a little after the start.
    while GetResourceState('zex_character') == 'started' and not pcall(MySQL.scalar.await, 'SELECT identifier FROM zex_character LIMIT 1') do
        Wait(1000)
    end

    isReady = true
end)

---@return boolean
function Characters.isReady()
    return isReady and exports['ascend-base']:IsDatabaseReady()
end

---Without zex_character, everybody has the look the game gives them.
---@return boolean
function Characters.hasLooks()
    return isReady and GetResourceState('zex_character') == 'started'
end

---@param birthdate any
---@return string date DD/MM/YYYY, or nothing: zex_character asks for it
local function toDate(birthdate)
    birthdate = tostring(birthdate or '')

    local year, month, day = birthdate:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
    if year then return ('%s/%s/%s'):format(day, month, year) end

    return birthdate:match('^%d%d/%d%d/%d%d%d%d$') or ''
end

---What has to be done before something else takes the place in zex_character.
---@param license string
---@return table[] queries
local function putAway(license)
    return {
        {
            query = 'UPDATE ascend_looks SET skin = COALESCE((SELECT skin FROM zex_character WHERE identifier = ?), skin) WHERE license = ? AND active = 1',
            values = { license, license },
        },
        {
            query = 'UPDATE ascend_looks SET active = 0 WHERE license = ?',
            values = { license },
        },
    }
end

---Gives zex_character the name and the look of this character.
---@param license string
---@param citizenid string
---@param charinfo table
---@return boolean isDone
function Characters.giveLook(license, citizenid, charinfo)
    local queries = putAway(license)

    queries[#queries + 1] = {
        query = 'INSERT INTO ascend_looks (citizenid, license, active) VALUES (?, ?, 1) ON DUPLICATE KEY UPDATE active = VALUES(active)',
        values = { citizenid, license },
    }

    queries[#queries + 1] = {
        query = [[INSERT INTO zex_character (identifier, firstname, lastname, dateofbirth, sex, skin)
            VALUES (?, ?, ?, ?, ?, (SELECT skin FROM ascend_looks WHERE citizenid = ?))
            ON DUPLICATE KEY UPDATE firstname = VALUES(firstname), lastname = VALUES(lastname),
            dateofbirth = VALUES(dateofbirth), sex = VALUES(sex), skin = VALUES(skin)]],
        values = {
            license,
            charinfo.firstname or '',
            charinfo.lastname or '',
            toDate(charinfo.birthdate),
            tonumber(charinfo.gender) == 1 and 'f' or 'm',
            citizenid,
        },
    }

    return MySQL.transaction.await(queries) and true or false
end

---Nobody's look: zex_character shows someone, and asks for nothing.
---@param license string
---@param gender? number
---@return boolean isDone
function Characters.giveNobody(license, gender)
    local queries = putAway(license)

    queries[#queries + 1] = {
        query = [[INSERT INTO zex_character (identifier, firstname, lastname, dateofbirth, sex, skin) VALUES (?, 'New', 'Player', '01/01/2000', ?, ?)
            ON DUPLICATE KEY UPDATE firstname = VALUES(firstname), lastname = VALUES(lastname),
            dateofbirth = VALUES(dateofbirth), sex = VALUES(sex), skin = VALUES(skin)]],
        values = { license, gender == 1 and 'f' or 'm', NOBODY[gender == 1 and 1 or 0] },
    }

    return MySQL.transaction.await(queries) and true or false
end

---@param license string
---@return string? citizenid the character whose look zex_character has now
function Characters.getActive(license)
    return MySQL.scalar.await('SELECT citizenid FROM ascend_looks WHERE license = ? AND active = 1', { license })
end

---@param license string
---@param citizenid string
---@return boolean
function Characters.hasLook(license, citizenid)
    local skin

    if Characters.getActive(license) == citizenid then
        skin = MySQL.scalar.await('SELECT skin FROM zex_character WHERE identifier = ?', { license })
    else
        skin = MySQL.scalar.await('SELECT skin FROM ascend_looks WHERE citizenid = ?', { citizenid })
    end

    return skin ~= nil
end

---The look made before this resource was there belongs to the character they played last.
---@param license string
---@param row { skin: string }
local function adoptLook(license, row)
    if NOBODY[0] == row.skin or NOBODY[1] == row.skin then return end
    if MySQL.scalar.await('SELECT citizenid FROM ascend_looks WHERE license = ? LIMIT 1', { license }) then return end

    local lastPlayed = MySQL.scalar.await('SELECT citizenid FROM players WHERE license = ? ORDER BY last_updated DESC LIMIT 1', { license })
    if not lastPlayed then return end

    MySQL.update.await('INSERT INTO ascend_looks (citizenid, license, skin, active) VALUES (?, ?, ?, 1)', { lastPlayed, license, row.skin })
end

---zex_character opens its own creation as soon as a player without a look joins. The choice comes first here: they get
---nobody's look meanwhile.
---@param license string
function Characters.prepareLook(license)
    if not Characters.hasLooks() then return end

    local row = MySQL.single.await('SELECT dateofbirth, skin FROM zex_character WHERE identifier = ?', { license })

    if row and row.skin then adoptLook(license, row) end
    if not row or not row.skin or row.dateofbirth == '' then Characters.giveNobody(license) end
end

---@param citizenid string
function Characters.deleteLook(citizenid)
    if not isReady then return end

    local look = MySQL.single.await('SELECT license, active FROM ascend_looks WHERE citizenid = ?', { citizenid })
    if not look then return end

    MySQL.update.await('DELETE FROM ascend_looks WHERE citizenid = ?', { citizenid })

    if tonumber(look.active) == 1 and Characters.hasLooks() then
        MySQL.update.await('DELETE FROM zex_character WHERE identifier = ?', { look.license })
    end
end

---A player who leaves without a character leaves nothing behind.
---@param license string
function Characters.removeNobody(license)
    MySQL.update.await('DELETE FROM zex_character WHERE identifier = ? AND skin IN (?, ?)', { license, NOBODY[0], NOBODY[1] })
end
