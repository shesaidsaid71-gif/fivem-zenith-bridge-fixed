if not Bridge then return end

local function notify(message, type, duration)
    type = type or 'info'
    duration = duration or 5000
    
    local system = Bridge.ui.notifications
    
    if system == 'ox_lib' then
        exports.ox_lib:notify({
            title = message,
            type = type == 'warning' and 'warning' or (type == 'error' and 'error' or (type == 'success' and 'success' or 'info')),
            duration = duration
        })
    elseif system == 'qb' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.Notify(message, type, duration)
    elseif system == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        ESX.ShowNotification(message, type, duration)
    else
        local color = ""
        if type == 'success' then color = "~g~"
        elseif type == 'error' then color = "~r~"
        elseif type == 'warning' then color = "~y~"
        elseif type == 'info' then color = "~b~"
        end
        BeginTextCommandThefeedPost("STRING")
        AddTextComponentSubstringPlayerName(color .. message)
        EndTextCommandThefeedPostTicker(false, true)
    end
end

local function notifyAdvanced(data)
    local system = Bridge.ui.notifications
    
    if system == 'ox_lib' then
        exports.ox_lib:notify({
            title = data.title or 'Notification',
            description = data.description or data.message,
            type = data.type or 'info',
            duration = data.duration or 5000,
            icon = data.icon,
            position = data.position or 'top-right'
        })
    elseif system == 'qb' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.Notify(data.message or data.description or data.title, data.type or 'info', data.duration or 5000)
    elseif system == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        ESX.ShowNotification(data.message or data.description or data.title, data.type or 'info', data.duration or 5000)
    else
        notify(data.message or data.description or data.title, data.type, data.duration)
    end
end

exports('Notify', notify)
exports('NotifyAdvanced', notifyAdvanced)

RegisterNetEvent('zenith_bridge:client:notify', function(message, type, duration)
    notify(message, type, duration)
end)

RegisterNetEvent('zenith_bridge:client:notifyAdvanced', function(data)
    notifyAdvanced(data)
end)
