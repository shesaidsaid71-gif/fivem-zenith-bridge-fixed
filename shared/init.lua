--[[
    zenith_bridge — shared/init.lua
    Framework detection engine and core bridge state.

    This file runs on BOTH client and server.
    It detects the active framework ONCE at resource start and stores
    the result in Bridge.framework for all downstream modules.

    Other modules should NEVER call GetResourceState themselves —
    always use Bridge.framework or the exports provided here.
]]

--- @class BridgeState
--- @field framework string The detected framework name
--- @field frameworkResource string|nil The resource name of the detected framework
--- @field frameworkObj table|nil The raw framework core object (QBCore, ESX, etc.)
--- @field adapters table<string, table> Loaded adapter modules (keyed by module name)
--- @field modules table<string, table> Loaded feature modules (keyed by module name)
--- @field ready boolean Whether the bridge has finished initialization
--- @field side string "client" or "server"
Bridge = Bridge or {}

Bridge.framework = 'standalone'
Bridge.frameworkResource = nil
Bridge.frameworkObj = nil
Bridge.adapters = {}
Bridge.modules = {}
Bridge.ready = false
Bridge.side = IsDuplicityVersion() and 'server' or 'client'
Bridge.version = Config.Version or '1.0.0'

---------------------------------------------------------------------------
-- Framework detection order (highest priority first)
---------------------------------------------------------------------------
local detectionOrder = {
    { name = 'qbox',       resource = 'qbx_core'     },
    { name = 'qbcore',     resource = 'qb-core'      },
    { name = 'esx',        resource = 'es_extended'   },
    { name = 'ox_core',    resource = 'ox_core'       },
}

---------------------------------------------------------------------------
-- UI system detection tables
-- Each entry: { configKey, convarValue, resourceName }
-- "auto" tries each in order; first found wins.
---------------------------------------------------------------------------
Bridge.uiSystems = {
    notifications = {
        { value = 'ox_lib',   resource = 'ox_lib'         },
        { value = 'qb',       resource = 'qb-core'        },
        { value = 'esx',      resource = 'es_extended'     },
    },
    target = {
        { value = 'ox_target', resource = 'ox_target'      },
        { value = 'qb-target', resource = 'qb-target'      },
        { value = 'qtarget',   resource = 'qtarget'        },
    },
    progressbar = {
        { value = 'ox_lib',   resource = 'ox_lib'          },
        { value = 'qb',       resource = 'progressbar'     },
    },
    inventory = {
        { value = 'ox_inventory',    resource = 'ox_inventory'    },
        { value = 'qb-inventory',    resource = 'qb-inventory'    },
        { value = 'qs-inventory',    resource = 'qs-inventory'    },
        { value = 'codem-inventory', resource = 'codem-inventory' },
    },
    input = {
        { value = 'ox_lib',   resource = 'ox_lib'          },
        { value = 'qb',       resource = 'qb-input'        },
    },
    context = {
        { value = 'ox_lib',   resource = 'ox_lib'          },
        { value = 'qb',       resource = 'qb-menu'         },
    },
    drawtext = {
        { value = 'ox_lib',   resource = 'ox_lib'          },
        { value = 'qb',       resource = 'qb-core'         },
    },
    skillcheck = {
        { value = 'ox_lib',   resource = 'ox_lib'          },
        { value = 'qb',       resource = 'qb-lock'         },
    },
}

-- Resolved UI system choices (populated during init)
Bridge.ui = {}

---------------------------------------------------------------------------
-- Debug print helper
---------------------------------------------------------------------------
function Bridge.debug(...)
    if Config.Debug then
        local prefix = ('^3[zenith_bridge:%s]^0 '):format(Bridge.side)
        print(prefix .. string.format(...))
    end
end

---------------------------------------------------------------------------
-- Detect the active framework
---------------------------------------------------------------------------
local function detectFramework()
    local override = Config.Framework

    if override and override ~= 'auto' then
        -- Manual override: validate the resource actually exists
        for _, fw in ipairs(detectionOrder) do
            if fw.name == override then
                local state = GetResourceState(fw.resource)
                if state ~= 'missing' and state ~= 'unknown' then
                    Bridge.framework = fw.name
                    Bridge.frameworkResource = fw.resource
                    Bridge.debug('Framework forced via convar: ^2%s^0 (%s)', fw.name, fw.resource)
                    return
                else
                    Bridge.debug('^1WARNING:^0 Framework override "%s" set but resource "%s" is %s. Falling back to auto-detect.', override, fw.resource, state)
                end
            end
        end
    end

    -- Auto-detect: first resource found in priority order wins
    for _, fw in ipairs(detectionOrder) do
        local state = GetResourceState(fw.resource)
        if state == 'started' or state == 'starting' then
            Bridge.framework = fw.name
            Bridge.frameworkResource = fw.resource
            Bridge.debug('Framework auto-detected: ^2%s^0 (%s)', fw.name, fw.resource)
            return
        end
    end

    Bridge.framework = 'standalone'
    Bridge.frameworkResource = nil
    Bridge.debug('^3No framework detected. Running in standalone mode.^0')
end

---------------------------------------------------------------------------
-- Detect the active UI systems (target, notifications, etc.)
---------------------------------------------------------------------------
local function detectUISystems()
    local configMap = {
        notifications = Config.Notifications,
        target        = Config.Target,
        progressbar   = Config.ProgressBar,
        inventory     = Config.Inventory,
        input         = Config.Input,
        context       = Config.Context,
        drawtext      = Config.DrawText,
        skillcheck    = Config.SkillCheck,
    }

    for system, candidates in pairs(Bridge.uiSystems) do
        local userChoice = configMap[system] or 'auto'

        if userChoice ~= 'auto' then
            -- Manual override
            Bridge.ui[system] = userChoice
            Bridge.debug('UI system "%s" forced via convar: ^2%s^0', system, userChoice)
        else
            -- Auto-detect: first available resource wins
            Bridge.ui[system] = 'none'
            for _, candidate in ipairs(candidates) do
                local state = GetResourceState(candidate.resource)
                if state == 'started' or state == 'starting' then
                    Bridge.ui[system] = candidate.value
                    Bridge.debug('UI system "%s" auto-detected: ^2%s^0 (%s)', system, candidate.value, candidate.resource)
                    break
                end
            end

            if Bridge.ui[system] == 'none' then
                Bridge.debug('^3UI system "%s": no compatible resource found. Using native/fallback.^0', system)
            end
        end
    end
end

---------------------------------------------------------------------------
-- Retrieve the raw framework core object
-- This is called after the adapter loads, but can also be called early
-- by modules that need direct framework access.
---------------------------------------------------------------------------
function Bridge.getCoreObject()
    if Bridge.frameworkObj then
        return Bridge.frameworkObj
    end

    if Bridge.framework == 'qbox' then
        Bridge.frameworkObj = exports.qbx_core:GetCoreObject()
    elseif Bridge.framework == 'qbcore' then
        Bridge.frameworkObj = exports['qb-core']:GetCoreObject()
    elseif Bridge.framework == 'esx' then
        Bridge.frameworkObj = exports.es_extended:getSharedObject()
    elseif Bridge.framework == 'ox_core' then
        -- ox_core uses modules, not a single core object
        Bridge.frameworkObj = {}
    else
        Bridge.frameworkObj = {}
    end

    return Bridge.frameworkObj
end

---------------------------------------------------------------------------
-- Register an adapter or module in the bridge
---------------------------------------------------------------------------
function Bridge.registerAdapter(name, adapter)
    Bridge.adapters[name] = adapter
    Bridge.debug('Adapter registered: ^2%s^0', name)
end

function Bridge.registerModule(name, mod)
    Bridge.modules[name] = mod
    Bridge.debug('Module registered: ^2%s^0', name)
end

---------------------------------------------------------------------------
-- Run detection
---------------------------------------------------------------------------
detectFramework()
detectUISystems()

---------------------------------------------------------------------------
-- Exports: Framework detection
---------------------------------------------------------------------------

--- Returns the name of the active framework ("qbox", "qbcore", "esx", "ox_core", "standalone")
exports('GetFramework', function()
    return Bridge.framework
end)

--- Returns the raw framework core object (QBCore, ESX, etc.)
exports('GetFrameworkObject', function()
    return Bridge.getCoreObject()
end)

--- Check if a specific framework is active
--- @param name string Framework name to check
--- @return boolean
exports('IsFramework', function(name)
    return Bridge.framework == name
end)

--- Returns the zenith_bridge version string
exports('GetBridgeVersion', function()
    return Bridge.version
end)

--- Returns the detected UI system for a given category
--- @param system string e.g. "target", "notifications", "inventory"
--- @return string The detected value or "none"
exports('GetUISystem', function(system)
    return Bridge.ui[system] or 'none'
end)

--- Returns whether the bridge is fully ready
exports('IsReady', function()
    return Bridge.ready
end)

---------------------------------------------------------------------------
-- Startup banner
---------------------------------------------------------------------------
local function printBanner()
    print('^5============================================^0')
    print('^5  zenith_bridge v' .. Bridge.version .. '^0')
    print('^5  Framework: ^2' .. Bridge.framework .. '^0')
    print('^5  Side: ^2' .. Bridge.side .. '^0')
    if Config.Debug then
        print('^5  Debug: ^3ENABLED^0')
    end
    print('^5============================================^0')
end

printBanner()
