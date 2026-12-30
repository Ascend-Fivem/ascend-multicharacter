Ascend = exports['ascend-base']:GetCoreObject({ 'Functions', 'Commands', 'Player' })

-- What the files of the server share.
Characters = {}

local MIN_LETTERS = 2
local MAX_LETTERS = 16
local MAX_NATIONALITY = 40
local DAYS = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }

local GENDERS = { male = 0, female = 1 }

local countries = {}
local badWords = {}

for _, country in ipairs(lib.loadJson('data.countries')) do countries[country] = true end
for _, word in ipairs(lib.loadJson('data.badwords')) do badWords[word] = true end

-- The characters of a player ------------------------------------------------------------------------

---How many characters this player can have.
---@param license string
---@return number
function Characters.getLimit(license)
    for _, player in ipairs(Config.PlayersNumberOfCharacters) do
        if player.license == license then return player.numberOfChars end
    end

    return Config.DefaultNumberOfCharacters
end

---@class Character
---@field citizenid string
---@field slot number
---@field charinfo table
---@field money table
---@field job table

---Their characters, each one in its own slot.
---@param license string
---@return Character[] characters
---@return string? lastPlayed
function Characters.get(license)
    local rows = MySQL.query.await('SELECT citizenid, cid, charinfo, money, job FROM players WHERE license = ? ORDER BY last_updated DESC', { license }) or {}
    local lastPlayed = rows[1] and rows[1].citizenid
    local bySlot, homeless = {}, {}

    for _, row in ipairs(rows) do
        local character = {
            citizenid = row.citizenid,
            slot = math.tointeger(tonumber(row.cid)),
            charinfo = json.decode(row.charinfo or '{}') or {},
            money = json.decode(row.money or '{}') or {},
            job = json.decode(row.job or '{}') or {},
        }

        if character.slot and character.slot > 0 and not bySlot[character.slot] then
            bySlot[character.slot] = character
        else
            homeless[#homeless + 1] = character
        end
    end

    -- Two characters with the same number: the second one takes the first free slot.
    for _, character in ipairs(homeless) do
        local slot = 1
        while bySlot[slot] do slot = slot + 1 end

        character.slot = slot
        bySlot[slot] = character
    end

    local characters = {}
    for _, character in pairs(bySlot) do characters[#characters + 1] = character end

    table.sort(characters, function(a, b) return a.slot < b.slot end)

    return characters, lastPlayed
end

---@param license string
---@param citizenid any
---@return Character? character nil if it isn't one of theirs
function Characters.find(license, citizenid)
    if type(citizenid) ~= 'string' then return end

    for _, character in ipairs((Characters.get(license))) do
        if character.citizenid == citizenid then return character end
    end
end

-- A new character -----------------------------------------------------------------------------------

---@param code number
---@return boolean
local function isLetter(code)
    if code < 128 then return code >= 65 and code <= 90 or code >= 97 and code <= 122 end
    if code == 0xD7 or code == 0xF7 then return false end -- the signs × and ÷

    return code >= 0xC0 and code < 0x2000 or code >= 0x3040 and code <= 0x9FFF or code >= 0xAC00 and code <= 0xD7A3
end

---Letters only, with a space, a hyphen or an apostrophe between them.
---@param value any
---@param maxLetters number
---@return string? name
local function toName(value, maxLetters)
    if type(value) ~= 'string' or #value > 200 or not utf8.len(value) then return end

    value = value:gsub('’', "'"):gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '')

    local length = utf8.len(value)
    if length < MIN_LETTERS or length > maxLetters then return end

    local wasLetter = false

    for _, code in utf8.codes(value) do
        local isSeparator = code == 32 or code == 39 or code == 45

        if not isLetter(code) and not (isSeparator and wasLetter) then return end

        wasLetter = not isSeparator
    end

    if not wasLetter then return end

    return (value:gsub('^%l', string.upper))
end

---Whole words only: "Hancock" is a name.
---@param value string
---@return boolean
local function hasBadWord(value)
    value = value:lower()
    if badWords[value] then return true end

    for word in value:gmatch("[^ '%-]+") do
        if badWords[word] then return true end
    end

    return false
end

---@param value any
---@return string? date DD/MM/YYYY
---@return string? problem
local function toBirthdate(value)
    if type(value) ~= 'table' then return nil, 'invalid_date' end

    local day = math.tointeger(tonumber(value.day))
    local month = math.tointeger(tonumber(value.month))
    local year = math.tointeger(tonumber(value.year))
    if not day or not month or not year or not DAYS[month] or year < 1000 or year > 9999 then return nil, 'invalid_date' end

    local isLeapYear = year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0)
    local lastDay = month == 2 and isLeapYear and 29 or DAYS[month]
    if day < 1 or day > lastDay then return nil, 'invalid_date' end

    local now = os.date('*t')
    local age = now.year - year
    if now.month < month or now.month == month and now.day < day then age = age - 1 end
    if age < Config.MinAge or age > Config.MaxAge then return nil, 'invalid_age' end

    return ('%02d/%02d/%04d'):format(day, month, year)
end

---Reads what the player filled in.
---@param form any
---@return table? charinfo
---@return string? problem the name of a text
---@return string? field
function Characters.readForm(form)
    if type(form) ~= 'table' then return nil, 'forgotten_field' end

    local charinfo = {}

    for _, field in ipairs({ 'firstname', 'lastname' }) do
        if type(form[field]) ~= 'string' or form[field]:match('^%s*$') then return nil, 'forgotten_field', field end

        charinfo[field] = toName(form[field], MAX_LETTERS)
        if not charinfo[field] then return nil, 'invalid_name', field end
        if hasBadWord(charinfo[field]) then return nil, 'profanity', field end
    end

    if Config.CustomNationality then
        charinfo.nationality = toName(form.nationality, MAX_NATIONALITY)
        if charinfo.nationality and hasBadWord(charinfo.nationality) then return nil, 'profanity', 'nationality' end
    else
        charinfo.nationality = countries[form.nationality] and form.nationality
    end

    if not charinfo.nationality then return nil, 'invalid_nationality', 'nationality' end

    charinfo.gender = GENDERS[form.gender]
    if not charinfo.gender then return nil, 'forgotten_field', 'gender' end

    local birthdate, problem = toBirthdate(form.birthdate)
    if not birthdate then return nil, problem, 'birthdate' end

    charinfo.birthdate = birthdate

    return charinfo
end

---@param license string
---@param slot any
---@return integer? slot nil if it is taken, or if they have no right to it
function Characters.getFreeSlot(license, slot)
    slot = math.tointeger(tonumber(slot))

    local limit = Characters.getLimit(license)
    local characters = Characters.get(license)
    if not slot or slot < 1 or slot > limit or #characters >= limit then return end

    for _, character in ipairs(characters) do
        if character.slot == slot then return end
    end

    return slot
end
