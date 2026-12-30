---@param source number
---@param text string
---@param kind 'success' | 'error'
local function notify(source, text, kind)
    if source == 0 then return print(text) end

    Ascend.Functions.Notify(source, text, kind)
end

Ascend.Commands.Add('logout', Lang:t('commands.logout_description'), {}, false, function(source)
    local player = source ~= 0 and Ascend.Functions.GetPlayer(source)
    if not player then return end

    local metadata = player.PlayerData.metadata
    if metadata.isdead or metadata.inlaststand then return notify(source, Lang:t('ui.not_down'), 'error') end

    if not lib.callback.await('ascend-multicharacter:canLeave', source) then
        return notify(source, Lang:t('ui.not_in_vehicle'), 'error')
    end

    Ascend.Player.Logout(source)
    TriggerClientEvent('ascend-multicharacter:client:chooseChar', source)
end, 'admin')

Ascend.Commands.Add('closeNUI', Lang:t('commands.closeNUI_description'), {}, false, function(source)
    if source ~= 0 then TriggerClientEvent('ascend-multicharacter:client:closeNUI', source) end
end)

Ascend.Commands.Add('deletechar', Lang:t('commands.deletechar_description'), {
    { name = Lang:t('commands.citizenid'), help = Lang:t('commands.citizenid_help') }
}, false, function(source, args)
    local citizenid = args[1]
    if not citizenid then return notify(source, Lang:t('notifications.forgot_citizenid'), 'error') end

    if not MySQL.scalar.await('SELECT citizenid FROM players WHERE citizenid = ?', { citizenid }) then
        return notify(source, Lang:t('ui.failed'), 'error')
    end

    Ascend.Player.ForceDeleteCharacter(citizenid)
    Characters.deleteLook(citizenid)
    notify(source, Lang:t('notifications.deleted_other_char', { citizenid = citizenid }), 'success')
end, 'god')
