-- ===========================================================================
-- zenith_bridge — Example Script (Interaction Point)
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- CLIENT SIDE (client.lua)
-- ---------------------------------------------------------------------------
CreateThread(function()
    while not exports.zenith_bridge:IsReady() do Wait(100) end

    -- Coords for an interaction sphere zone (e.g. clocking in/out)
    local coords = vec3(441.13, -981.89, 30.68)

    exports.zenith_bridge:CreateSphereZone("zenith_duty_zone", coords, 2.0, {
        debug = true,
        onEnter = function()
            -- Show instructions when entering zone
            exports.zenith_bridge:ShowDrawText("[E] Toggle Duty State", "left")
        end,
        onExit = function()
            -- Hide instructions when leaving zone
            exports.zenith_bridge:HideDrawText()
        end,
        inside = function()
            -- Listen for E press
            if IsControlJustPressed(0, 38) then -- E key
                exports.zenith_bridge:HideDrawText()
                
                -- Toggle duty state with progress bar
                local finished = exports.zenith_bridge:ProgressBar({
                    duration = 3000,
                    label = "Signing on/off duty...",
                    canCancel = true,
                    disable = { move = true, car = true }
                })
                
                if finished then
                    -- Trigger duty callback
                    exports.zenith_bridge:TriggerCallback("zenith_example:toggleDuty", function(onDuty)
                        if onDuty then
                            exports.zenith_bridge:Notify("You are now ON duty!", "success")
                        else
                            exports.zenith_bridge:Notify("You are now OFF duty!", "info")
                        end
                    end)
                end
                
                -- Re-draw text UI
                exports.zenith_bridge:ShowDrawText("[E] Toggle Duty State", "left")
            end
        end
    })
end)


-- ---------------------------------------------------------------------------
-- SERVER SIDE (server.lua)
-- ---------------------------------------------------------------------------
CreateThread(function()
    while not exports.zenith_bridge:IsReady() do Wait(100) end

    -- Keep track of state
    local dutyStates = {}

    exports.zenith_bridge:CreateCallback("zenith_example:toggleDuty", function(source, cb)
        local src = source
        local player = exports.zenith_bridge:GetPlayer(src)
        if not player then return cb(false) end

        -- Toggle state
        dutyStates[src] = not (dutyStates[src] or false)
        
        -- Update job duty state (if framework supports setJob/onduty, else metadata/memory)
        exports.zenith_bridge:SetMetadata(src, "onDuty", dutyStates[src])
        
        cb(dutyStates[src])
    end)
end)
