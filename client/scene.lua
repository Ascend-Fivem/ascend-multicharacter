-- What the files of the client share.
Characters = {}

-- The character of the player in front of a camera, while they choose.
local KEEP_STILL_EVERY = 200
local TOO_FAR = 1.0
local PAUSE_CONTROLS = { 199, 200 }

local camera
local isHudHidden = false

---@return boolean
function Characters.isDressed()
    return Characters.dressed ~= false
end

-- zex_character says when it changes the person or the clothes, and when it's done.
AddEventHandler('zex:onCharacterReady', function(isReady)
    Characters.dressed = isReady == true
end)

---@param check fun(): any
---@param timeout number milliseconds
---@return boolean isDone
function Characters.waitUntil(check, timeout)
    local last = GetGameTimer() + timeout

    while not check() do
        if GetGameTimer() > last then return false end
        Wait(50)
    end

    return true
end

---@return number meters
local function getDistance()
    return #(GetEntityCoords(PlayerPedId()) - Config.Place.xyz)
end

---Brings the player to the place where they choose.
function Characters.goToPlace()
    if getDistance() < 5.0 then return end

    local place = Config.Place

    TriggerEvent('Ascend:Command:TeleportToCoords', place.x, place.y, place.z, place.w)
    Characters.waitUntil(function()
        return getDistance() < 5.0 and HasCollisionLoadedAroundEntity(PlayerPedId()) == true
    end, 10000)
end

---The game makes a new body for each person: it is told again each time.
---@param coords vector3
local function keepStill(coords)
    local ped = PlayerPedId()

    if #(GetEntityCoords(ped) - coords) > TOO_FAR then SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, false) end

    SetEntityHeading(ped, Config.Place.w)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)

    if ZexM.SetPlayerPosed then ZexM.SetPlayerPosed(true) end
end

---@param coords vector3 where the character stands
---@return number camera
local function createCamera(coords)
    local settings = Config.Camera
    local heading = math.rad(Config.Place.w)

    return CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA',
        coords.x - math.sin(heading) * settings.distance,
        coords.y + math.cos(heading) * settings.distance,
        coords.z + settings.height,
        settings.angle, 0.0, Config.Place.w + 180.0, settings.fov, true, 2)
end

local function hideInterface()
    -- 1 or true: another script hides it already, it isn't shown again here.
    local isHidden = IsHudHidden()

    if not isHidden or isHidden == 0 then
        isHudHidden = true
        DisplayHud(false)
    end

    if ZexM.SetOtherNuiFramesVisible then ZexM.SetOtherNuiFramesVisible(cache.resource, false) end
end

function Characters.openScene()
    if camera then return end

    local coords = GetEntityCoords(PlayerPedId())
    local own = createCamera(coords)

    camera = own
    keepStill(coords)
    hideInterface()
    RenderScriptCams(true, false, 0, true, true)

    CreateThread(function()
        while camera == own do
            if Characters.isDressed() then keepStill(coords) end
            Wait(KEEP_STILL_EVERY)
        end
    end)

    CreateThread(function()
        while camera == own do
            for _, control in ipairs(PAUSE_CONTROLS) do DisableControlAction(0, control, true) end
            Wait(0)
        end
    end)
end

function Characters.closeScene()
    if not camera then return end

    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(camera, false)
    camera = nil

    local ped = PlayerPedId()

    if ZexM.SetPlayerPosed then ZexM.SetPlayerPosed(false) end

    SetEntityInvincible(ped, false)
    FreezeEntityPosition(ped, false)

    if isHudHidden then DisplayHud(true) end
    isHudHidden = false

    if ZexM.SetOtherNuiFramesVisible then ZexM.SetOtherNuiFramesVisible(cache.resource, true) end
end
