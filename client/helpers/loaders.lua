if not Bridge then return end

local function requestModel(model, timeout)
    timeout = timeout or 5000
    local hash = type(model) == 'string' and GetHashKey(model) or model
    if not IsModelInCdimage(hash) then return false end
    if not HasModelLoaded(hash) then
        RequestModel(hash)
        local start = GetGameTimer()
        while not HasModelLoaded(hash) do
            Wait(0)
            if GetGameTimer() - start > timeout then
                Bridge.debug('^1Timeout loading model: %s^0', model)
                return false
            end
        end
    end
    return true
end

local function requestAnimDict(dict, timeout)
    timeout = timeout or 5000
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        local start = GetGameTimer()
        while not HasAnimDictLoaded(dict) do
            Wait(0)
            if GetGameTimer() - start > timeout then
                Bridge.debug('^1Timeout loading anim dict: %s^0', dict)
                return false
            end
        end
    end
    return true
end

local function requestAnimSet(set, timeout)
    timeout = timeout or 5000
    if not HasAnimSetLoaded(set) then
        RequestAnimSet(set)
        local start = GetGameTimer()
        while not HasAnimSetLoaded(set) do
            Wait(0)
            if GetGameTimer() - start > timeout then
                Bridge.debug('^1Timeout loading anim set: %s^0', set)
                return false
            end
        end
    end
    return true
end

local function requestTextureDict(dict, timeout)
    timeout = timeout or 5000
    if not HasStreamedTextureDictLoaded(dict) then
        RequestStreamedTextureDict(dict, false)
        local start = GetGameTimer()
        while not HasStreamedTextureDictLoaded(dict) do
            Wait(0)
            if GetGameTimer() - start > timeout then
                Bridge.debug('^1Timeout loading texture dict: %s^0', dict)
                return false
            end
        end
    end
    return true
end

local function requestPtfxAsset(asset, timeout)
    timeout = timeout or 5000
    if not HasNamedPtfxAssetLoaded(asset) then
        RequestNamedPtfxAsset(asset)
        local start = GetGameTimer()
        while not HasNamedPtfxAssetLoaded(asset) do
            Wait(0)
            if GetGameTimer() - start > timeout then
                Bridge.debug('^1Timeout loading ptfx asset: %s^0', asset)
                return false
            end
        end
    end
    return true
end

local function requestScaleformMovie(name, timeout)
    timeout = timeout or 5000
    local scaleform = RequestScaleformMovie(name)
    local start = GetGameTimer()
    while not HasScaleformMovieLoaded(scaleform) do
        Wait(0)
        if GetGameTimer() - start > timeout then
            Bridge.debug('^1Timeout loading scaleform: %s^0', name)
            return 0
        end
    end
    return scaleform
end

exports('RequestModel', requestModel)
exports('RequestAnimDict', requestAnimDict)
exports('RequestAnimSet', requestAnimSet)
exports('RequestTextureDict', requestTextureDict)
exports('RequestPtfxAsset', requestPtfxAsset)
exports('RequestScaleformMovie', requestScaleformMovie)
