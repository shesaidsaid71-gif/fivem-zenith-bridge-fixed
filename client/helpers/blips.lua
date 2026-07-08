if not Bridge then return end

local function makeBlip(data)
    local coords = data.coords
    local sprite = data.sprite or 1
    local color = data.color or 0
    local scale = data.scale or 0.8
    local label = data.label or "Blip"
    
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, sprite)
    SetBlipColour(blip, color)
    SetBlipScale(blip, scale)
    SetBlipAsShortRange(blip, true)
    
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(label)
    EndTextCommandSetBlipName(blip)
    
    return blip
end

local function removeBlip(blip)
    if DoesBlipExist(blip) then
        RemoveBlip(blip)
    end
end

exports('MakeBlip', makeBlip)
exports('RemoveBlip', removeBlip)
