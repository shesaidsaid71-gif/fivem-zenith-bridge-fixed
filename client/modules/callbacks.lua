if not Bridge then return end

local pendingCallbacks = {}
local requestCounter = 0

RegisterNetEvent('zenith_bridge:client:callbackResponse', function(requestId, ...)
    local cb = pendingCallbacks[requestId]
    if cb then
        cb(...)
        pendingCallbacks[requestId] = nil
    end
end)

local function triggerCallbackFallback(name, cb, ...)
    requestCounter = requestCounter + 1
    local id = requestCounter
    pendingCallbacks[id] = cb
    TriggerServerEvent('zenith_bridge:server:triggerCallback', name, id, ...)
end

local function triggerCallback(name, cb, ...)
    local fw = Bridge.framework

    if fw == 'qbox' or fw == 'ox_core' then
        local success, err = pcall(function()
            exports.ox_lib:callback(name, false, cb, ...)
        end)
        if not success then
            triggerCallbackFallback(name, cb, ...)
        end
    elseif fw == 'qbcore' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.TriggerCallback(name, cb, ...)
    elseif fw == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()
        ESX.TriggerServerCallback(name, cb, ...)
    else
        triggerCallbackFallback(name, cb, ...)
    end
end

exports('TriggerCallback', triggerCallback)

exports('TriggerCallbackSync', function(name, ...)
    local p = promise.new()
    triggerCallback(name, function(...)
        p:resolve({...})
    end, ...)
    return table.unpack(Citizen.Await(p))
end)
