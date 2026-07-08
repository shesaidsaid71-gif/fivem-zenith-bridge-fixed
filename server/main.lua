--[[
    zenith_bridge — server/main.lua
    Server-side entry point.

    Responsibilities:
    1. Load the correct framework adapter based on Bridge.framework
    2. Initialize all server modules
    3. Register the bridge as "ready"
    4. Listen for player connect/disconnect and emit normalized events
]]

---------------------------------------------------------------------------
-- Adapter loading
-- Same pattern as client: each adapter file self-registers via glob,
-- and only the matching adapter's init is called.
---------------------------------------------------------------------------

--- Called by each adapter file to register itself.
--- @param name string Framework name (must match Bridge.framework)
--- @param adapter table The adapter table with all required methods
function Bridge.registerServerAdapter(name, adapter)
    Bridge.adapters[name] = adapter
    Bridge.debug('Server adapter available: ^2%s^0', name)
end

---------------------------------------------------------------------------
-- The active adapter reference (set during init)
---------------------------------------------------------------------------
Bridge.server = nil

---------------------------------------------------------------------------
-- Initialize the bridge
---------------------------------------------------------------------------
local function initBridge()
    local adapterName = Bridge.framework
    local adapter = Bridge.adapters[adapterName]

    if not adapter then
        Bridge.debug('^1No server adapter found for framework: %s^0', adapterName)
        return
    end

    Bridge.server = adapter
    Bridge.debug('Server adapter activated: ^2%s^0', adapterName)

    -- Call the adapter's init method if it exists
    if adapter.init then
        adapter.init()
    end

    -- Mark the bridge as ready
    Bridge.ready = true
    Bridge.debug('^2Server bridge ready!^0')
end

---------------------------------------------------------------------------
-- Player dropped event (framework-independent)
-- The adapter should call Bridge.onPlayerDropped(source, reason)
-- when a player disconnects, and this will emit the normalized event.
---------------------------------------------------------------------------
function Bridge.onPlayerDropped(source, reason)
    TriggerEvent('zenith_bridge:server:playerDropped', source, reason)
    Bridge.debug('Player dropped: ^2%d^0 (reason: %s)', source, reason or 'unknown')
end

---------------------------------------------------------------------------
-- Player loaded event (called by adapters)
---------------------------------------------------------------------------
function Bridge.onPlayerLoaded(source, playerData)
    TriggerEvent('zenith_bridge:server:playerLoaded', source, playerData)
    Bridge.debug('Player loaded: ^2%d^0', source)
end

---------------------------------------------------------------------------
-- Fallback: listen for the native FiveM playerDropped event
-- This catches disconnects even if the framework adapter doesn't handle them.
---------------------------------------------------------------------------
AddEventHandler('playerDropped', function(reason)
    local src = source
    Bridge.onPlayerDropped(src, reason)
end)

---------------------------------------------------------------------------
-- Wait for framework, then initialize
---------------------------------------------------------------------------
CreateThread(function()
    -- Small delay to allow all adapter files to self-register
    Wait(0)

    -- If the framework resource isn't started yet, wait for it
    if Bridge.frameworkResource then
        local attempts = 0
        while GetResourceState(Bridge.frameworkResource) ~= 'started' and attempts < 100 do
            Wait(100)
            attempts = attempts + 1
        end

        if GetResourceState(Bridge.frameworkResource) ~= 'started' then
            Bridge.debug('^1Framework resource "%s" did not start after 10 seconds.^0', Bridge.frameworkResource)
        end
    end

    initBridge()
end)
