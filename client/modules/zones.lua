if not Bridge then return end

local zones = {}

local function createBoxZone(id, coords, size, rotation, data)
    if zones[id] then
        pcall(function() zones[id]:remove() end)
    end
    
    local success, zone = pcall(function()
        return exports.ox_lib:boxZone({
            coords = coords,
            size = size,
            rotation = rotation or 0.0,
            debug = data.debug or false,
            onEnter = data.onEnter,
            onExit = data.onExit,
            inside = data.inside
        })
    end)
    
    if success then
        zones[id] = zone
        return true
    end
    return false
end

local function createSphereZone(id, coords, radius, data)
    if zones[id] then
        pcall(function() zones[id]:remove() end)
    end
    
    local success, zone = pcall(function()
        return exports.ox_lib:sphereZone({
            coords = coords,
            radius = radius,
            debug = data.debug or false,
            onEnter = data.onEnter,
            onExit = data.onExit,
            inside = data.inside
        })
    end)
    
    if success then
        zones[id] = zone
        return true
    end
    return false
end

local function createPolyZone(id, points, data)
    if zones[id] then
        pcall(function() zones[id]:remove() end)
    end
    
    local success, zone = pcall(function()
        return exports.ox_lib:polyZone({
            points = points,
            thickness = data.thickness or 4.0,
            debug = data.debug or false,
            onEnter = data.onEnter,
            onExit = data.onExit,
            inside = data.inside
        })
    end)
    
    if success then
        zones[id] = zone
        return true
    end
    return false
end

local function destroyZone(id)
    if zones[id] then
        pcall(function()
            zones[id]:remove()
        end)
        zones[id] = nil
        return true
    end
    return false
end

exports('CreateBoxZone', createBoxZone)
exports('CreateSphereZone', createSphereZone)
exports('CreatePolyZone', createPolyZone)
exports('DestroyZone', destroyZone)
