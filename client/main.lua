--[[
    zenith_bridge — client/main.lua
    Client-side entry point.

    Responsibilities:
    1. Wait for the framework to be ready (player loaded)
    2. Load the correct framework adapter based on Bridge.framework
    3. Initialize all client modules
    4. Register the bridge as "ready" and fire the playerLoaded event
]]

---------------------------------------------------------------------------
-- Adapter loading
-- The glob pattern in fxmanifest.lua auto-includes all files in
-- client/framework/*.lua, but each adapter self-registers only if
-- its framework matches. This avoids runtime file loading issues.
---------------------------------------------------------------------------

--- Called by each adapter file to register itself.
--- Only the matching adapter's init function will be called.
--- @param name string Framework name (must match Bridge.framework)
--- @param adapter table The adapter table with all required methods
function Bridge.registerClientAdapter(name, adapter)
    Bridge.adapters[name] = adapter
    Bridge.debug('Client adapter available: ^2%s^0', name)
end

---------------------------------------------------------------------------
-- The active adapter reference (set during init)
---------------------------------------------------------------------------
Bridge.client = nil

---------------------------------------------------------------------------
-- Initialize the bridge once the correct adapter is available
---------------------------------------------------------------------------
local function initBridge()
    local adapterName = Bridge.framework
    local adapter = Bridge.adapters[adapterName]

    if not adapter then
        Bridge.debug('^1No client adapter found for framework: %s^0', adapterName)
        Bridge.debug('^3Available adapters: %s^0', table.concat(
            (function()
                local keys = {}
                for k in pairs(Bridge.adapters) do keys[#keys + 1] = k end
                return keys
            end)(), ', '
        ))
        return
    end

    Bridge.client = adapter
    Bridge.debug('Client adapter activated: ^2%s^0', adapterName)

    -- Call the adapter's init method if it exists
    if adapter.init then
        adapter.init()
    end

    -- Mark the bridge as ready
    Bridge.ready = true
    Bridge.debug('^2Client bridge ready!^0')
end

---------------------------------------------------------------------------
-- Wait for the framework to be available, then initialize
-- This handles the case where the framework resource might start
-- after zenith_bridge (though it shouldn't with proper ensure order).
---------------------------------------------------------------------------
CreateThread(function()
    -- Small delay to allow all adapter files to self-register via glob loading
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
