local HOLD = 120           -- seconds the loading screen can wait for the characters
local ASK_EVERY = 5000
local DRESS_TIMEOUT = 30000
local ARRIVE_TIMEOUT = 20000
local FADE = 300
local UI_PREFIX = '^ui%.'

local isOpen = false
local isBusy = false
local hasAnswer = false
local hasArrived = false

---@return boolean
local function isLoading()
    return GetIsLoadingScreenActive() or ZexM.IsLoadingScreenShown ~= nil and ZexM.IsLoadingScreenShown()
end

-- First, before anything waits: the loading screen stays until the characters are here.
local isHeld = isLoading() and ZexM.HoldArrival and ZexM.HoldArrival(cache.resource, HOLD)

local function release()
    if isHeld then ZexM.ReleaseArrival(cache.resource) end
    isHeld = false
end

local function fadeOut()
    DoScreenFadeOut(FADE)
    Wait(FADE + 100)
end

local function fadeIn()
    DoScreenFadeIn(FADE)
end

-- The window ----------------------------------------------------------------------------------------

---The texts of the page, in the language of the server.
---@return table<string, string>
local function getTexts()
    local texts = {}

    for key in pairs((Lang.fallback or Lang).phrases) do
        if key:find(UI_PREFIX) then texts[key:gsub(UI_PREFIX, '')] = Lang:t(key) end
    end

    return texts
end

local function showPage()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'show' })
end

local function hidePage()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hide' })
end

local function open()
    isOpen = true

    -- Behind the loading screen, ZexM puts the player at this place with it.
    local setArrivalPoint = ZexMSetArrivalPoint or SixMSetArrivalPoint
    local place = Config.Place

    if isLoading() and setArrivalPoint then setArrivalPoint(place.x, place.y, place.z, place.w) end

    release()
    while isLoading() do Wait(100) end

    fadeOut()
    Characters.goToPlace()
    Characters.waitUntil(Characters.isDressed, DRESS_TIMEOUT)
    Characters.openScene()
    TriggerServerEvent('ascend-multicharacter:server:opened')
    showPage()
    fadeIn()
end

local function close()
    if not isOpen then return end

    isOpen = false
    hidePage()
    Characters.closeScene()
end

RegisterNetEvent('ascend-multicharacter:client:characters', function(data)
    hasAnswer = true

    SendNUIMessage({
        action = 'characters',
        data = data,
        texts = getTexts(),
        countries = not Config.CustomNationality and lib.loadJson('data.countries') or nil,
    })

    if not isOpen then open() end
end)

-- They have a character already: this resource was restarted while they play.
RegisterNetEvent('ascend-multicharacter:client:playing', function()
    hasAnswer = true
    release()
end)

local function ask()
    hasAnswer = false

    while not hasAnswer do
        TriggerServerEvent('ascend-multicharacter:server:ask')
        Wait(ASK_EVERY)
    end
end

CreateThread(ask)

-- For the other scripts, once they have logged the player out.
RegisterNetEvent('ascend-multicharacter:client:chooseChar', function()
    if isOpen or not hasAnswer then return end

    fadeOut()
    ask()
end)

RegisterNetEvent('ascend-multicharacter:client:closeNUI', function()
    if LocalPlayer.state.isLoggedIn then close() end
end)

-- What the player does ------------------------------------------------------------------------------

---@param isChanging boolean? zex_character is putting another look on
local function waitForLook(isChanging)
    if isChanging then Characters.waitUntil(Characters.isDressed, DRESS_TIMEOUT) end
end

RegisterNetEvent('Ascend:Client:OnPlayerLoaded', function()
    hasArrived = true
end)

---The world stays hidden until the player is in it, with the right look or in front of the screen to make it.
---@param toCome? string 'creation' or 'look'
local function enterWorld(toCome)
    Characters.waitUntil(function() return hasArrived end, ARRIVE_TIMEOUT)

    if toCome then
        Characters.waitUntil(function() return not Characters.isDressed() end, 5000)
        Characters.waitUntil(Characters.isDressed, DRESS_TIMEOUT)
    end

    if toCome == 'creation' then Characters.waitUntil(IsNuiFocused, 10000) end

    fadeIn()
end

---Enters the world with this character, or with the new one.
---@param citizenid? string
---@return boolean isDone
---@return string? problem
local function play(citizenid)
    fadeOut()

    -- Everything is given back first: the game then moves the player where the character was left.
    Characters.closeScene()
    hasArrived = false

    local isDone, result = lib.callback.await('ascend-multicharacter:play', false, citizenid)

    if not isDone then
        Characters.openScene()
        fadeIn()

        return false, result
    end

    close()
    CreateThread(function() enterWorld(result) end)

    return true
end

---One thing at a time, even with two clicks.
---@param name string
---@param run fun(request: table): boolean, string?, string?
local function onPage(name, run)
    RegisterNUICallback(name, function(request, cb)
        if isBusy or not isOpen then return cb({ isDone = false }) end

        isBusy = true
        local success, isDone, problem, field = pcall(run, request)
        isBusy = false

        if not success then
            lib.print.error(isDone)
            isDone, problem = false, 'failed'
        end

        cb({ isDone = isDone == true, problem = problem, field = field })
    end)
end

onPage('show', function(request)
    local isDone, result = lib.callback.await('ascend-multicharacter:show', false, request.citizenid)
    if not isDone then return false, result end

    waitForLook(result)

    return true
end)

onPage('play', function(request)
    return play(request.citizenid)
end)

onPage('create', function(request)
    local isDone, result, field = lib.callback.await('ascend-multicharacter:create', false, request.slot, request.form)
    if not isDone then return false, result, field end

    waitForLook(result)

    return play()
end)

onPage('delete', function(request)
    local isDone, result = lib.callback.await('ascend-multicharacter:delete', false, request.citizenid)
    if not isDone then return false, result end

    waitForLook(result)

    return true
end)

lib.callback.register('ascend-multicharacter:canLeave', function()
    return not isOpen and not IsPedInAnyVehicle(PlayerPedId(), false)
end)

-- Never a page without a mouse, or a player left in the dark --------------------------------------

-- ZexM takes the mouse back when a menu of the game opens.
AddEventHandler('sixm:focusLost', function(resource)
    if resource ~= cache.resource or not isOpen then return end

    Wait(500)
    if isOpen then SetNuiFocus(true, true) end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end

    release()

    if isOpen then
        close()
        DoScreenFadeIn(0)
    end
end)
