if not Bridge then return end

local function makePed(data)
    local model = data.model
    local coords = data.coords
    local heading = data.heading or 0.0
    local networked = data.networked or false
    
    if not exports.zenith_bridge:RequestModel(model) then
        return 0
    end
    
    local ped = CreatePed(0, type(model) == 'string' and GetHashKey(model) or model, coords.x, coords.y, coords.z, heading, networked, true)
    
    if data.scenario then
        TaskStartScenarioInPlace(ped, data.scenario, 0, true)
    elseif data.anim then
        if exports.zenith_bridge:RequestAnimDict(data.anim.dict) then
            TaskPlayAnim(ped, data.anim.dict, data.anim.clip, 8.0, -8.0, -1, data.anim.flag or 1, 0.0, false, false, false)
        end
    end
    
    if data.freeze then
        FreezeEntityPosition(ped, true)
    end
    
    if data.invincible then
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
    end
    
    SetModelAsNoLongerNeeded(type(model) == 'string' and GetHashKey(model) or model)
    return ped
end

local function deletePed(ped)
    if DoesEntityExist(ped) then
        SetEntityAsMissionEntity(ped, true, true)
        DeletePed(ped)
    end
end

local function freezePed(ped, toggle)
    if DoesEntityExist(ped) then
        FreezeEntityPosition(ped, toggle)
    end
end

exports('MakePed', makePed)
exports('DeletePed', deletePed)
exports('FreezePed', freezePed)
