if not Bridge then return end

local function progressBar(data)
    local system = Bridge.ui.progressbar
    
    if system == 'ox_lib' then
        return exports.ox_lib:progressBar({
            duration = data.duration,
            label = data.label,
            useWhileDead = data.useWhileDead,
            canCancel = data.canCancel,
            disable = {
                move = data.disable and data.disable.move or false,
                car = data.disable and data.disable.car or false,
                combat = data.disable and data.disable.combat or false,
                mouse = data.disable and data.disable.mouse or false,
            },
            anim = data.anim and {
                dict = data.anim.dict,
                clip = data.anim.clip,
                flag = data.anim.flag,
            } or nil,
            prop = data.prop and {
                model = data.prop.model,
                bone = data.prop.bone,
                pos = data.prop.pos,
                rot = data.prop.rot,
            } or nil,
        }) or false
    elseif system == 'qb' then
        local p = promise.new()
        exports['progressbar']:Progress({
            name = "zenith_progress",
            duration = data.duration,
            label = data.label,
            useWhileDead = data.useWhileDead,
            canCancel = data.canCancel,
            controlDisables = {
                disableMovement = data.disable and data.disable.move or false,
                disableCarMovement = data.disable and data.disable.car or false,
                disableMouse = data.disable and data.disable.mouse or false,
                disableCombat = data.disable and data.disable.combat or false,
            },
            animation = data.anim and {
                animDict = data.anim.dict,
                animName = data.anim.clip,
                flags = data.anim.flag,
            } or {},
            prop = data.prop and {
                model = data.prop.model,
                bone = data.prop.bone,
                coords = data.prop.pos,
                rotation = data.prop.rot,
            } or {},
        }, function(cancelled)
            p:resolve(not cancelled)
        end)
        return Citizen.Await(p)
    else
        -- Fallback
        local duration = data.duration or 3000
        Wait(duration)
        return true
    end
end

local function progressCircle(data)
    local system = Bridge.ui.progressbar
    
    if system == 'ox_lib' then
        return exports.ox_lib:progressCircle({
            duration = data.duration,
            label = data.label,
            useWhileDead = data.useWhileDead,
            canCancel = data.canCancel,
            disable = {
                move = data.disable and data.disable.move or false,
                car = data.disable and data.disable.car or false,
                combat = data.disable and data.disable.combat or false,
                mouse = data.disable and data.disable.mouse or false,
            },
            anim = data.anim and {
                dict = data.anim.dict,
                clip = data.anim.clip,
                flag = data.anim.flag,
            } or nil,
            prop = data.prop and {
                model = data.prop.model,
                bone = data.prop.bone,
                pos = data.prop.pos,
                rot = data.prop.rot,
            } or nil,
        }) or false
    else
        -- Circle fallback to normal progress bar
        return progressBar(data)
    end
end

exports('ProgressBar', progressBar)
exports('ProgressCircle', progressCircle)
