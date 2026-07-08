--[[
    zenith_bridge — client/modules/player.lua
    Client-side player module — unified player data access.

    This module wraps the active framework adapter's player methods
    and exposes them as zenith_bridge exports.

    All methods delegate to Bridge.client (the active adapter).
]]

if not Bridge then return end

---------------------------------------------------------------------------
-- Cached player state (updated by adapter events)
---------------------------------------------------------------------------
local playerLoaded = false

---------------------------------------------------------------------------
-- Event setup: listen for framework player events via adapter
---------------------------------------------------------------------------
CreateThread(function()
    -- Wait for the bridge to be ready
    while not Bridge.ready do Wait(100) end

    local adapter = Bridge.client
    if not adapter then return end

    -- Register normalized event listeners
    if adapter.onPlayerLoaded then
        adapter.onPlayerLoaded(function()
            playerLoaded = true
            TriggerEvent('zenith_bridge:client:playerLoaded')
            Bridge.debug('Player loaded event fired')
        end)
    end

    if adapter.onPlayerUnloaded then
        adapter.onPlayerUnloaded(function()
            playerLoaded = false
            TriggerEvent('zenith_bridge:client:playerUnloaded')
            Bridge.debug('Player unloaded event fired')
        end)
    end

    if adapter.onJobUpdate then
        adapter.onJobUpdate(function(old, new)
            TriggerEvent('zenith_bridge:client:jobUpdated', { old = old, new = new })
        end)
    end

    if adapter.onGangUpdate then
        adapter.onGangUpdate(function(old, new)
            TriggerEvent('zenith_bridge:client:gangUpdated', { old = old, new = new })
        end)
    end

    if adapter.onMoneyUpdate then
        adapter.onMoneyUpdate(function(moneyType, oldAmount, newAmount)
            TriggerEvent('zenith_bridge:client:moneyUpdated', {
                type = moneyType,
                old = oldAmount,
                new = newAmount,
            })
        end)
    end
end)

---------------------------------------------------------------------------
-- Exports: Player data access
-- Each export delegates to the active adapter with safety checks.
---------------------------------------------------------------------------

exports('GetPlayerData', function()
    if not Bridge.client then return {} end
    return Bridge.client.getPlayerData()
end)

exports('GetPlayerJob', function()
    if not Bridge.client then return { name = 'none', label = 'None', grade = 0, gradeLabel = 'None', onDuty = false } end
    return Bridge.client.getPlayerJob()
end)

exports('GetPlayerGang', function()
    if not Bridge.client then return nil end
    return Bridge.client.getPlayerGang()
end)

exports('GetPlayerName', function()
    if not Bridge.client then return 'Unknown' end
    return Bridge.client.getPlayerName()
end)

exports('GetPlayerIdentifier', function()
    if not Bridge.client then return '' end
    return Bridge.client.getPlayerIdentifier()
end)

exports('GetPlayerMoney', function(moneyType)
    if not Bridge.client then return 0 end
    return Bridge.client.getPlayerMoney(moneyType or 'cash')
end)

exports('GetPlayerMetadata', function(key)
    if not Bridge.client then return nil end
    return Bridge.client.getPlayerMetadata(key)
end)

exports('IsPlayerDead', function()
    if not Bridge.client then return false end
    return Bridge.client.isPlayerDead()
end)

exports('IsPlayerLoaded', function()
    if not Bridge.client then return false end
    return Bridge.client.isPlayerLoaded()
end)

exports('HasJob', function(jobName, minGrade)
    if not Bridge.client then return false end
    return Bridge.client.hasJob(jobName, minGrade)
end)

exports('HasGang', function(gangName, minGrade)
    if not Bridge.client then return false end
    return Bridge.client.hasGang(gangName, minGrade)
end)

exports('HasItem', function(itemName, amount)
    if not Bridge.client then return false end
    return Bridge.client.hasItem(itemName, amount)
end)

exports('HasGroup', function(groupName)
    if not Bridge.client then return false end
    -- Check job first, then gang
    if Bridge.client.hasJob(groupName) then return true end
    if Bridge.client.hasGang and Bridge.client.hasGang(groupName) then return true end
    return false
end)
