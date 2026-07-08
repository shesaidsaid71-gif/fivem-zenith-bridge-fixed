-- ===========================================================================
-- zenith_bridge — Example Script (Simple Shop System)
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- CLIENT SIDE (client.lua)
-- ---------------------------------------------------------------------------
local function openShopMenu()
    local shopItems = {
        { label = "Sandwich ($10)", item = "sandwich", price = 10 },
        { label = "Water ($5)", item = "water", price = 5 },
    }

    local menuOptions = {}
    for i, item in ipairs(shopItems) do
        menuOptions[#menuOptions + 1] = {
            title = item.label,
            description = "Buy one " .. item.label,
            icon = "fas fa-shopping-cart",
            onSelect = function()
                -- Trigger server callback to buy item
                exports.zenith_bridge:TriggerCallback("zenith_example:buyItem", function(success, message)
                    if success then
                        exports.zenith_bridge:Notify(message, "success")
                    else
                        exports.zenith_bridge:Notify(message, "error")
                    end
                end, item.item, item.price)
            end
        }
    end

    exports.zenith_bridge:OpenContext({
        id = "zenith_example_shop",
        title = "Convenience Store",
        options = menuOptions
    })
end

-- Open shop using command or zone
RegisterCommand("openshop", function()
    openShopMenu()
end, false)


-- ---------------------------------------------------------------------------
-- SERVER SIDE (server.lua)
-- ---------------------------------------------------------------------------
CreateThread(function()
    while not exports.zenith_bridge:IsReady() do Wait(100) end

    exports.zenith_bridge:CreateCallback("zenith_example:buyItem", function(source, cb, itemName, price)
        local src = source
        local cash = exports.zenith_bridge:GetPlayerMoney(src, "cash")

        if cash < price then
            return cb(false, "You do not have enough cash!")
        end

        -- Remove cash
        local paid = exports.zenith_bridge:RemoveMoney(src, "cash", price, "Store purchase")
        if paid then
            -- Add item
            local given = exports.zenith_bridge:AddItem(src, itemName, 1)
            if given then
                return cb(true, "Successfully purchased 1x " .. itemName)
            else
                -- refund if item add fails
                exports.zenith_bridge:AddMoney(src, "cash", price, "Refund store purchase")
                return cb(false, "Failed to give item. Refunded cash.")
            end
        end
        cb(false, "Transaction failed.")
    end)
end)
