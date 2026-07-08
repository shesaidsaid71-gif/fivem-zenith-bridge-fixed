if not Bridge then return end

local function makeProp(data)
    local model = data.model
    local coords = data.coords
    local networked = data.networked or false
    
    if not exports.zenith_bridge:RequestModel(model) then
        return 0
    end
    
    local prop = CreateObject(type(model) == 'string' and GetHashKey(model) or model, coords.x, coords.y, coords.z, networked, true, false)
    
    if data.freeze then
        FreezeEntityPosition(prop, true)
    end
    
    if data.invincible then
        SetEntityInvincible(prop, true)
    end
    
    SetModelAsNoLongerNeeded(type(model) == 'string' and GetHashKey(model) or model)
    return prop
end

local function attachProp(entity, data)
    local model = data.model
    local bone = data.bone or 0
    local pos = data.pos or vec3(0.0, 0.0, 0.0)
    local rot = data.rot or vec3(0.0, 0.0, 0.0)
    
    local prop = makeProp({
        model = model,
        coords = GetEntityCoords(entity),
        networked = true
    })
    
    if prop ~= 0 then
        AttachEntityToEntity(prop, entity, GetPedBoneIndex(entity, bone), pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 1, true)
    end
    return prop
end

local function deleteProp(prop)
    if DoesEntityExist(prop) then
        SetEntityAsMissionEntity(prop, true, true)
        DeleteObject(prop)
    end
end

exports('MakeProp', makeProp)
exports('AttachProp', attachProp)
exports('DeleteProp', deleteProp)
