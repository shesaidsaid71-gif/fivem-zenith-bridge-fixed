if not Bridge then return end

local function spawnVehicle(model, coords, heading)
    heading = heading or 0.0
    if not exports.zenith_bridge:RequestModel(model) then
        return 0
    end
    
    local hash = type(model) == 'string' and GetHashKey(model) or model
    local vehicle = CreateVehicle(hash, coords.x, coords.y, coords.z, heading, true, false)
    
    local start = GetGameTimer()
    while not DoesEntityExist(vehicle) do
        Wait(0)
        if GetGameTimer() - start > 3000 then
            return 0
        end
    end
    
    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehicleHasBeenOwnedByPlayer(vehicle, true)
    SetVehicleNeedsToBeHotwired(vehicle, false)
    SetModelAsNoLongerNeeded(hash)
    return vehicle
end

local function deleteVehicle(vehicle)
    if DoesEntityExist(vehicle) then
        SetEntityAsMissionEntity(vehicle, true, true)
        DeleteVehicle(vehicle)
    end
end

local function getVehicleProperties(vehicle)
    if not DoesEntityExist(vehicle) then return {} end
    
    if Bridge.client and Bridge.client.getVehicleProperties then
        return Bridge.client.getVehicleProperties(vehicle)
    end
    
    local success, result = pcall(function()
        return exports.ox_lib:getVehicleProperties(vehicle)
    end)
    if success then return result end
    
    local color1, color2 = GetVehicleColours(vehicle)
    return {
        model = GetEntityModel(vehicle),
        plate = GetVehicleNumberPlateText(vehicle),
        color1 = color1,
        color2 = color2,
    }
end

local function setVehicleProperties(vehicle, props)
    if not DoesEntityExist(vehicle) or not props then return end
    
    if Bridge.client and Bridge.client.setVehicleProperties then
        Bridge.client.setVehicleProperties(vehicle, props)
        return
    end
    
    local success = pcall(function()
        exports.ox_lib:setVehicleProperties(vehicle, props)
    end)
    if success then return end
    
    if props.plate then
        SetVehicleNumberPlateText(vehicle, props.plate)
    end
    if props.color1 or props.color2 then
        local c1, c2 = GetVehicleColours(vehicle)
        SetVehicleColours(vehicle, props.color1 or c1, props.color2 or c2)
    end
end

local function getClosestVehicle(coords, radius)
    coords = coords or GetEntityCoords(PlayerPedId())
    radius = radius or 5.0
    
    local success, result = pcall(function()
        return exports.ox_lib:getClosestVehicle(coords, radius, true)
    end)
    if success and result then return result end
    
    local vehicles = GetGamePool('CVehicle')
    local closestVehicle = 0
    local closestDistance = radius
    
    for _, veh in ipairs(vehicles) do
        local vehCoords = GetEntityCoords(veh)
        local distance = #(coords - vehCoords)
        if distance < closestDistance then
            closestDistance = distance
            closestVehicle = veh
        end
    end
    
    return closestVehicle ~= 0 and closestVehicle or nil
end

exports('SpawnVehicle', spawnVehicle)
exports('DeleteVehicle', deleteVehicle)
exports('GetVehicleProperties', getVehicleProperties)
exports('SetVehicleProperties', setVehicleProperties)
exports('GetClosestVehicle', getClosestVehicle)
