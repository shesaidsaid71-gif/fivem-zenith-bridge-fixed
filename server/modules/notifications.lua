if not Bridge then return end

local function notify(source, message, type, duration)
    TriggerClientEvent('zenith_bridge:client:notify', source, message, type or 'info', duration or 5000)
end

local function notifyAdvanced(source, data)
    TriggerClientEvent('zenith_bridge:client:notifyAdvanced', source, data)
end

exports('Notify', notify)
exports('NotifyAdvanced', notifyAdvanced)
