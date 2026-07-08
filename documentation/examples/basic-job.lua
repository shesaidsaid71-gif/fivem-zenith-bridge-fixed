-- ===========================================================================
-- zenith_bridge — Example Script (Basic Job)
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- CLIENT SIDE (client.lua)
-- ---------------------------------------------------------------------------
local function searchTrashCan(entity)
    -- Check if player has correct job (e.g. garbage collector or police searching for clues)
    local job = exports.zenith_bridge:GetPlayerJob()
    
    if job.name ~= 'garbage' then
        exports.zenith_bridge:Notify("You are not a garbage collector!", "error")
        return
    end

    -- Run progress bar
    local success = exports.zenith_bridge:ProgressBar({
        duration = 5000,
        label = "Searching trash can...",
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = "amb@prop_human_bum_shopping_cart@male@idle_a",
            clip = "idle_c",
            flag = 49
        }
    })

    if not success then
        exports.zenith_bridge:Notify("Cancelled searching.", "warning")
        return
    end

    -- Trigger server callback to reward player
    exports.zenith_bridge:TriggerCallback("zenith_example:rewardSearch", function(rewarded, itemName)
        if rewarded then
            exports.zenith_bridge:Notify("You found: " .. itemName .. "!", "success")
        else
            exports.zenith_bridge:Notify("You found nothing.", "info")
        end
    end)
end

-- Set up target zone for trash bin models
CreateThread(function()
    -- Wait for bridge to be ready
    while not exports.zenith_bridge:IsReady() do Wait(100) end

    local trashModels = {
        `prop_bin_01a`, `prop_bin_03a`, `prop_bin_05a`, `prop_bin_07a`
    }

    exports.zenith_bridge:AddTargetModel(trashModels, {
        options = {
            {
                label = "Search Trash",
                icon = "fas fa-search",
                onSelect = function(entity)
                    searchTrashCan(entity)
                end,
                distance = 1.5
            }
        }
    })
end)


-- ---------------------------------------------------------------------------
-- SERVER SIDE (server.lua)
-- ---------------------------------------------------------------------------
CreateThread(function()
    -- Wait for bridge to be ready
    while not exports.zenith_bridge:IsReady() do Wait(100) end

    -- Register callback
    exports.zenith_bridge:CreateCallback("zenith_example:rewardSearch", function(source, cb)
        local src = source
        local player = exports.zenith_bridge:GetPlayer(src)
        if not player then return cb(false) end

        -- 50% chance of finding an item
        if math.random(100) > 50 then
            local itemName = "plastic"
            local amount = math.random(1, 3)
            
            -- Give item using bridge inventory exports
            local given = exports.zenith_bridge:AddItem(src, itemName, amount)
            if given then
                -- Give $50 cash reward as well
                exports.zenith_bridge:AddMoney(src, "cash", 50, "Trash search bonus")
                return cb(true, amount .. "x " .. itemName)
            end
        end
        
        cb(false)
    end)
end)
