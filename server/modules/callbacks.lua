if not Bridge then return end

local callbacks = {}

exports('CreateCallback', function(name, cb)
    if Bridge.server and Bridge.server.createCallback then
        Bridge.server.createCallback(name, cb)
        return
    end

    callbacks[name] = cb
    Bridge.debug('Registered fallback server callback: %s', name)
end)

-- Fallback callback execution listener
RegisterNetEvent('zenith_bridge:server:triggerCallback', function(name, requestId, ...)
    local src = source
    local cb = callbacks[name]
    if not cb then
        Bridge.debug('^1Callback "%s" not found!^0', name)
        TriggerClientEvent('zenith_bridge:client:callbackResponse', src, requestId, nil)
        return
    end

    cb(src, function(...)
        TriggerClientEvent('zenith_bridge:client:callbackResponse', src, requestId, ...)
    end, ...)
end)
