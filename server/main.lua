-- The choice of the character. The game of the player only asks: which characters are theirs, and what they may do with
-- them, is decided here.
local OWN_WORLD = 2000000 -- plus their number: the world where a player is alone while they choose

---@class Session
---@field license string
---@field home? string the character they played last
---@field wearing? string the character whose look they have now
---@field newCharacter? { cid: number, charinfo: table } filled in, not made yet

---@type table<number, Session?>
local sessions = {}

---@type table<string, true?> licenses with something going on: one thing at a time
local busy = {}

---@param source number
---@return boolean
local function isPlaying(source)
    return Ascend.Functions.GetPlayer(source) ~= nil
end

---Runs something for a player, unless something else is going on for them.
---@param license string
---@param run fun(): ...
---@return boolean isDone
---@return any ...
local function alone(license, run)
    if busy[license] then return false, 'busy' end

    busy[license] = true
    local results = table.pack(pcall(run))
    busy[license] = nil

    if not results[1] then
        lib.print.error(results[2])
        return false, 'failed'
    end

    return table.unpack(results, 2, results.n)
end

---@param source number
---@param isAlone boolean
local function setOwnWorld(source, isAlone)
    SetPlayerRoutingBucket(source, isAlone and OWN_WORLD + source or 0)
end

-- The list ------------------------------------------------------------------------------------------

---@param source number
---@param session Session
local function sendCharacters(source, session)
    local characters, lastPlayed = Characters.get(session.license)
    local list = {}
    local isHomeThere = false

    for index, character in ipairs(characters) do
        local charinfo = character.charinfo

        if character.citizenid == session.home then isHomeThere = true end

        list[index] = {
            citizenid = character.citizenid,
            slot = character.slot,
            name = ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''),
            job = character.job.label or '',
            cash = tonumber(character.money.cash) or 0,
            bank = tonumber(character.money.bank) or 0,
        }
    end

    if not isHomeThere then session.home = lastPlayed end

    TriggerClientEvent('ascend-multicharacter:client:characters', source, {
        characters = list,
        limit = Characters.getLimit(session.license),
        selected = session.home,
        canDelete = Config.EnableDeleteButton == true,
    })
end

---@param source number
---@param license string
local function startSession(source, license)
    while not Characters.isReady() do
        Wait(250)
        if not GetPlayerName(source) then return end
    end

    if not exports['ascend-base']:AdmitPlayer(source) then return end

    Characters.prepareLook(license)

    local session = sessions[source] or { license = license }
    session.wearing = Characters.getActive(license)
    session.newCharacter = nil
    sessions[source] = session

    if ZexM.AllowPlayerTeleport then ZexM.AllowPlayerTeleport(source, Config.Place.x, Config.Place.y, Config.Place.z) end

    sendCharacters(source, session)
end

-- Asked again by their game until there is an answer.
RegisterNetEvent('ascend-multicharacter:server:ask', function()
    local source = source
    local license = Ascend.Functions.GetIdentifier(source, 'license')

    if not license then return end
    if isPlaying(source) then return TriggerClientEvent('ascend-multicharacter:client:playing', source) end

    alone(license, function() startSession(source, license) end)
end)

RegisterNetEvent('ascend-multicharacter:server:opened', function()
    local source = source

    if sessions[source] and not isPlaying(source) then setOwnWorld(source, true) end
end)

-- What they do there --------------------------------------------------------------------------------

---@param name string
---@param run fun(source: number, session: Session, ...): ...
local function onRequest(name, run)
    lib.callback.register(('ascend-multicharacter:%s'):format(name), function(source, ...)
        local session = sessions[source]
        local values = table.pack(...)

        if not session or isPlaying(source) then return false, 'failed' end

        return alone(session.license, function() return run(source, session, table.unpack(values, 1, values.n)) end)
    end)
end

---zex_character reads the look again, and puts it on.
---@param source number
local function putOnLook(source)
    TriggerEvent('zex:characterSwitched', source)
end

---Shows a character on the player, if it has a look.
---@param source number
---@param session Session
---@param character Character
---@return boolean isChanging
local function showCharacter(source, session, character)
    if session.wearing == character.citizenid then return false end
    if not Characters.hasLooks() or not Characters.hasLook(session.license, character.citizenid) then return false end
    if not Characters.giveLook(session.license, character.citizenid, character.charinfo) then return false end

    session.wearing = character.citizenid
    putOnLook(source)

    return true
end

---@param source number
---@param session Session
---@param gender? number
---@return boolean isChanging
local function showNobody(source, session, gender)
    if not Characters.hasLooks() or not Characters.giveNobody(session.license, gender) then return false end

    session.wearing = nil
    putOnLook(source)

    return true
end

onRequest('show', function(source, session, citizenid)
    local character = Characters.find(session.license, citizenid)
    if not character then return false, 'failed' end

    return true, showCharacter(source, session, character)
end)

-- The character is only made once the player enters with it: see "play".
onRequest('create', function(source, session, slot, form)
    slot = Characters.getFreeSlot(session.license, slot)
    if not slot then return false, 'no_slot' end

    local charinfo, problem, field = Characters.readForm(form)
    if not charinfo then return false, problem, field end

    session.newCharacter = { cid = slot, charinfo = charinfo }

    return true, showNobody(source, session, charinfo.gender)
end)

---@return boolean isDone
---@return string? result a problem, or what is still to come once they are there: 'creation' or 'look'
onRequest('play', function(source, session, citizenid)
    local newCharacter = not citizenid and session.newCharacter or nil

    if citizenid and not Characters.find(session.license, citizenid) or not citizenid and not newCharacter then
        return false, 'failed'
    end

    setOwnWorld(source, false)

    local loaded = exports['ascend-base']:LoadCharacter(source, citizenid, newCharacter)

    if not loaded then
        setOwnWorld(source, true)
        return false, 'failed'
    end

    session.home = loaded
    session.newCharacter = nil

    if not Characters.hasLooks() or session.wearing == loaded then return true end

    return true, Characters.hasLook(session.license, loaded) and 'look' or 'creation'
end)

onRequest('delete', function(source, session, citizenid)
    local character = Config.EnableDeleteButton and Characters.find(session.license, citizenid)

    if not character or not Ascend.Player.DeleteCharacter(source, citizenid) then return false, 'failed' end

    Characters.deleteLook(citizenid)

    if session.home == citizenid then session.home = nil end

    -- Nobody stands there with the look of a character that is gone.
    local isChanging = session.wearing == citizenid and showNobody(source, session)

    sendCharacters(source, session)

    return true, isChanging
end)

-- Entering and leaving ------------------------------------------------------------------------------

-- They are where the character was left. If it isn't the one they look like, zex_character dresses it now, or opens its
-- screen to make its look.
RegisterNetEvent('Ascend:Server:OnPlayerLoaded', function()
    local source = source
    local session = sessions[source]
    local player = session and Ascend.Functions.GetPlayer(source)

    if not player or not Characters.hasLooks() then return end

    local citizenid = player.PlayerData.citizenid
    if session.wearing == citizenid then return end

    -- A short way: they can be there before the answer to "play" is.
    while busy[session.license] do Wait(50) end

    alone(session.license, function()
        if Characters.giveLook(session.license, citizenid, player.PlayerData.charinfo) then
            session.wearing = citizenid
            putOnLook(source)
        end
    end)
end)

-- Before the game of the player starts.
AddEventHandler('playerConnecting', function()
    local license = Ascend.Functions.GetIdentifier(source, 'license')
    if not license then return end

    CreateThread(function()
        local success, problem = pcall(Characters.prepareLook, license)

        if not success then lib.print.error(problem) end
    end)
end)

---@param license string
---@return boolean
local function isBack(license)
    for _, session in pairs(sessions) do
        if session.license == license then return true end
    end

    return false
end

-- They left while they looked at another character: the look of the one they played last goes back in place.
AddEventHandler('playerDropped', function()
    local session = sessions[source]
    sessions[source] = nil

    if not session or not Characters.hasLooks() or isBack(session.license) then return end

    CreateThread(function()
        if not session.home then return Characters.removeNobody(session.license) end
        if session.wearing == session.home then return end

        local character = Characters.find(session.license, session.home)

        if character then Characters.giveLook(session.license, session.home, character.charinfo) end
    end)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end

    for source in pairs(sessions) do
        if not isPlaying(source) then setOwnWorld(source, false) end
    end
end)
