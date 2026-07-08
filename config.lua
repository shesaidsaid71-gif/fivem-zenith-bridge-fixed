--[[
    zenith_bridge — config.lua
    Global bridge configuration using convars for server.cfg customization.

    All settings can be overridden in server.cfg using setr:
        setr zenith:framework "auto"
        setr zenith:notifications "auto"
        setr zenith:target "auto"
        setr zenith:debug "false"
]]

Config = {}

---------------------------------------------------------------------------
-- Framework selection
-- Options: "auto" | "qbox" | "qbcore" | "esx" | "ox_core" | "standalone"
-- "auto" detects the active framework at runtime (recommended)
---------------------------------------------------------------------------
Config.Framework = GetConvar('zenith:framework', 'auto')

---------------------------------------------------------------------------
-- UI system overrides
-- Each setting controls which resource handles that UI element.
-- "auto" will detect the best available option at startup.
---------------------------------------------------------------------------

-- Notification system: "auto" | "ox_lib" | "qb" | "esx" | "native"
Config.Notifications = GetConvar('zenith:notifications', 'auto')

-- Target/interaction system: "auto" | "ox_target" | "qb-target" | "qtarget" | "interact"
Config.Target = GetConvar('zenith:target', 'auto')

-- Progress bar: "auto" | "ox_lib" | "qb"
Config.ProgressBar = GetConvar('zenith:progressbar', 'auto')

-- Inventory system: "auto" | "ox_inventory" | "qb-inventory" | "qs-inventory" | "codem-inventory"
Config.Inventory = GetConvar('zenith:inventory', 'auto')

-- Input dialogs: "auto" | "ox_lib" | "qb"
Config.Input = GetConvar('zenith:input', 'auto')

-- Context menus: "auto" | "ox_lib" | "qb"
Config.Context = GetConvar('zenith:context', 'auto')

-- DrawText UI: "auto" | "ox_lib" | "qb"
Config.DrawText = GetConvar('zenith:drawtext', 'auto')

-- Skill check: "auto" | "ox_lib" | "qb"
Config.SkillCheck = GetConvar('zenith:skillcheck', 'auto')

---------------------------------------------------------------------------
-- Debug & development
---------------------------------------------------------------------------

-- Enable debug prints (framework detection, adapter loading, module init)
Config.Debug = GetConvar('zenith:debug', 'false') == 'true'

-- Check for zenith_bridge updates on resource start
Config.VersionCheck = true

-- Resource version (for version check)
Config.Version = GetResourceMetadata(GetCurrentResourceName(), 'version', 0) or '1.0.0'

---------------------------------------------------------------------------
-- Locale
---------------------------------------------------------------------------
Config.Locale = GetConvar('zenith:locale', 'en')

---------------------------------------------------------------------------
-- Resource name cache (used internally)
---------------------------------------------------------------------------
Config.ResourceName = GetCurrentResourceName()
