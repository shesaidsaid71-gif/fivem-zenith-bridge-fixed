if not Bridge then return end

local function playScreenEffect(effect, duration, loop)
    StartScreenEffect(effect, duration or 0, loop or false)
end

local function stopScreenEffect(effect)
    StopScreenEffect(effect)
end

local function setTimecycleModifier(modifier)
    SetTimecycleModifier(modifier)
end

local function clearTimecycleModifier()
    ClearTimecycleModifier()
end

exports('PlayScreenEffect', playScreenEffect)
exports('StopScreenEffect', stopScreenEffect)
exports('SetTimecycleModifier', setTimecycleModifier)
exports('ClearTimecycleModifier', clearTimecycleModifier)
