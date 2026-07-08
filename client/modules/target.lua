if not Bridge then return end

local function convertOptionsToOx(options)
    local oxOptions = {}
    for _, opt in ipairs(options) do
        oxOptions[#oxOptions + 1] = {
            label = opt.label,
            icon = opt.icon,
            distance = opt.distance,
            onSelect = opt.onSelect and function(data)
                opt.onSelect(data.entity)
            end or nil,
            canInteract = opt.canInteract and function(entity, distance, coords, name, bone)
                return opt.canInteract(entity, distance, coords)
            end or nil,
            groups = opt.job or opt.gang,
        }
    end
    return oxOptions
end

local function convertOptionsToQB(options)
    local qbOptions = {}
    for _, opt in ipairs(options) do
        qbOptions[#qbOptions + 1] = {
            label = opt.label,
            icon = opt.icon,
            action = opt.onSelect and function(entity)
                opt.onSelect(entity)
            end or nil,
            canInteract = opt.canInteract and function(entity)
                return opt.canInteract(entity, 0, GetEntityCoords(entity))
            end or nil,
            job = opt.job,
            gang = opt.gang,
        }
    end
    return qbOptions
end

local function addBoxZone(name, data)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:addBoxZone({
            name = name,
            coords = data.coords,
            size = data.size or vec3(1.0, 1.0, 1.0),
            rotation = data.rotation or 0.0,
            debug = data.debug or false,
            options = convertOptionsToOx(data.options)
        })
    elseif system == 'qb-target' or system == 'qtarget' then
        local size = data.size or vec3(1.0, 1.0, 1.0)
        local minZ = data.coords.z - (size.z / 2)
        local maxZ = data.coords.z + (size.z / 2)
        local options = convertOptionsToQB(data.options)
        
        exports['qb-target']:AddBoxZone(name, data.coords, size.x, size.y, {
            name = name,
            heading = data.rotation or 0.0,
            debugPoly = data.debug or false,
            minZ = minZ,
            maxZ = maxZ
        }, {
            options = options,
            distance = data.distance or 2.5
        })
    end
end

local function addCircleZone(name, data)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:addSphereZone({
            name = name,
            coords = data.coords,
            radius = data.radius or 1.0,
            debug = data.debug or false,
            options = convertOptionsToOx(data.options)
        })
    elseif system == 'qb-target' or system == 'qtarget' then
        local options = convertOptionsToQB(data.options)
        exports['qb-target']:AddCircleZone(name, data.coords, data.radius or 1.0, {
            name = name,
            useZ = true,
            debugPoly = data.debug or false
        }, {
            options = options,
            distance = data.distance or 2.5
        })
    end
end

local function addTargetEntity(entity, data)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:addLocalEntity(entity, convertOptionsToOx(data.options))
    elseif system == 'qb-target' or system == 'qtarget' then
        exports['qb-target']:AddTargetEntity(entity, {
            options = convertOptionsToQB(data.options),
            distance = data.distance or 2.5
        })
    end
end

local function addTargetModel(models, data)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:addModel(models, convertOptionsToOx(data.options))
    elseif system == 'qb-target' or system == 'qtarget' then
        exports['qb-target']:AddTargetModel(models, {
            options = convertOptionsToQB(data.options),
            distance = data.distance or 2.5
        })
    end
end

local function addGlobalPlayer(data)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:addGlobalPlayer(convertOptionsToOx(data.options))
    elseif system == 'qb-target' or system == 'qtarget' then
        exports['qb-target']:AddGlobalPlayer({
            options = convertOptionsToQB(data.options),
            distance = data.distance or 2.5
        })
    end
end

local function addGlobalVehicle(data)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:addGlobalVehicle(convertOptionsToOx(data.options))
    elseif system == 'qb-target' or system == 'qtarget' then
        exports['qb-target']:AddGlobalVehicle({
            options = convertOptionsToQB(data.options),
            distance = data.distance or 2.5
        })
    end
end

local function removeZone(name)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:removeZone(name)
    elseif system == 'qb-target' or system == 'qtarget' then
        exports['qb-target']:RemoveZone(name)
    end
end

local function removeTargetEntity(entity, labels)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:removeLocalEntity(entity, labels)
    elseif system == 'qb-target' or system == 'qtarget' then
        exports['qb-target']:RemoveTargetEntity(entity, labels)
    end
end

local function removeTargetModel(models, labels)
    local system = Bridge.ui.target
    
    if system == 'ox_target' then
        exports.ox_target:removeModel(models, labels)
    elseif system == 'qb-target' or system == 'qtarget' then
        exports['qb-target']:RemoveTargetModel(models, labels)
    end
end

exports('AddBoxZone', addBoxZone)
exports('AddCircleZone', addCircleZone)
exports('AddTargetEntity', addTargetEntity)
exports('AddTargetModel', addTargetModel)
exports('AddGlobalPlayer', addGlobalPlayer)
exports('AddGlobalVehicle', addGlobalVehicle)
exports('RemoveZone', removeZone)
exports('RemoveTargetEntity', removeTargetEntity)
exports('RemoveTargetModel', removeTargetModel)
