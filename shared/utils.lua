--[[
    zenith_bridge — shared/utils.lua
    Pure utility functions with ZERO framework dependency.

    These functions are available on both client and server via the Bridge.utils table
    and also exported for external use. They never call framework APIs or reference
    Bridge.framework — they are pure Lua helpers.
]]

Bridge.utils = {}
local utils = Bridge.utils

---------------------------------------------------------------------------
-- String utilities
---------------------------------------------------------------------------

--- Trim whitespace from both ends of a string
--- @param s string
--- @return string
function utils.trim(s)
    if type(s) ~= 'string' then return '' end
    return s:match('^%s*(.-)%s*$') or ''
end

--- Capitalize the first letter of a string
--- @param s string
--- @return string
function utils.capitalize(s)
    if type(s) ~= 'string' or #s == 0 then return '' end
    return s:sub(1, 1):upper() .. s:sub(2)
end

--- Split a string by a delimiter
--- @param s string
--- @param delimiter string
--- @return table
function utils.split(s, delimiter)
    if type(s) ~= 'string' then return {} end
    delimiter = delimiter or ','
    local result = {}
    for match in (s .. delimiter):gmatch('(.-)' .. delimiter) do
        result[#result + 1] = match
    end
    return result
end

--- Check if a string starts with a given prefix
--- @param s string
--- @param prefix string
--- @return boolean
function utils.startsWith(s, prefix)
    if type(s) ~= 'string' or type(prefix) ~= 'string' then return false end
    return s:sub(1, #prefix) == prefix
end

--- Check if a string ends with a given suffix
--- @param s string
--- @param suffix string
--- @return boolean
function utils.endsWith(s, suffix)
    if type(s) ~= 'string' or type(suffix) ~= 'string' then return false end
    return s:sub(-#suffix) == suffix
end

---------------------------------------------------------------------------
-- Table utilities
---------------------------------------------------------------------------

--- Shallow copy a table
--- @param t table
--- @return table
function utils.shallowCopy(t)
    if type(t) ~= 'table' then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[k] = v
    end
    return copy
end

--- Deep copy a table (recursive)
--- @param t table
--- @param seen? table Internal cycle detection
--- @return table
function utils.deepCopy(t, seen)
    if type(t) ~= 'table' then return t end
    seen = seen or {}
    if seen[t] then return seen[t] end

    local copy = {}
    seen[t] = copy
    for k, v in pairs(t) do
        copy[utils.deepCopy(k, seen)] = utils.deepCopy(v, seen)
    end
    setmetatable(copy, utils.deepCopy(getmetatable(t), seen))
    return copy
end

--- Merge two tables (source values overwrite target)
--- @param target table
--- @param source table
--- @return table target The merged table
function utils.merge(target, source)
    if type(target) ~= 'table' then target = {} end
    if type(source) ~= 'table' then return target end
    for k, v in pairs(source) do
        if type(v) == 'table' and type(target[k]) == 'table' then
            utils.merge(target[k], v)
        else
            target[k] = v
        end
    end
    return target
end

--- Get the length of a table (works for both arrays and hash maps)
--- @param t table
--- @return number
function utils.tableSize(t)
    if type(t) ~= 'table' then return 0 end
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

--- Check if a table contains a value
--- @param t table
--- @param value any
--- @return boolean
function utils.tableContains(t, value)
    if type(t) ~= 'table' then return false end
    for _, v in pairs(t) do
        if v == value then return true end
    end
    return false
end

--- Find the key for a given value in a table
--- @param t table
--- @param value any
--- @return any|nil key
function utils.tableFind(t, value)
    if type(t) ~= 'table' then return nil end
    for k, v in pairs(t) do
        if v == value then return k end
    end
    return nil
end

--- Filter a table based on a predicate function
--- @param t table
--- @param predicate function(value, key): boolean
--- @return table
function utils.tableFilter(t, predicate)
    if type(t) ~= 'table' then return {} end
    local result = {}
    for k, v in pairs(t) do
        if predicate(v, k) then
            result[#result + 1] = v
        end
    end
    return result
end

--- Map a table through a transform function
--- @param t table
--- @param transform function(value, key): any
--- @return table
function utils.tableMap(t, transform)
    if type(t) ~= 'table' then return {} end
    local result = {}
    for k, v in pairs(t) do
        result[k] = transform(v, k)
    end
    return result
end

---------------------------------------------------------------------------
-- Number utilities
---------------------------------------------------------------------------

--- Clamp a number between min and max
--- @param n number
--- @param min number
--- @param max number
--- @return number
function utils.clamp(n, min, max)
    if n < min then return min end
    if n > max then return max end
    return n
end

--- Round a number to a given number of decimal places
--- @param n number
--- @param decimals? number Default 0
--- @return number
function utils.round(n, decimals)
    decimals = decimals or 0
    local mult = 10 ^ decimals
    return math.floor(n * mult + 0.5) / mult
end

--- Format a number with commas (e.g. 1000000 → "1,000,000")
--- @param n number
--- @return string
function utils.formatNumber(n)
    local formatted = tostring(math.floor(n))
    local k
    while true do
        formatted, k = formatted:gsub('^(-?%d+)(%d%d%d)', '%1,%2')
        if k == 0 then break end
    end
    return formatted
end

--- Format a number as currency (e.g. 1500 → "$1,500")
--- @param n number
--- @param symbol? string Default "$"
--- @return string
function utils.formatMoney(n, symbol)
    symbol = symbol or '$'
    return symbol .. utils.formatNumber(n)
end

---------------------------------------------------------------------------
-- Time utilities
---------------------------------------------------------------------------

--- Format milliseconds to a human-readable string (e.g. 65000 → "1m 5s")
--- @param ms number
--- @return string
function utils.formatTime(ms)
    local seconds = math.floor(ms / 1000)
    local minutes = math.floor(seconds / 60)
    seconds = seconds % 60

    if minutes > 0 then
        return ('%dm %ds'):format(minutes, seconds)
    end
    return ('%ds'):format(seconds)
end

--- Get current timestamp in seconds
--- @return number
function utils.timestamp()
    return os.time()
end

---------------------------------------------------------------------------
-- Type checking / safety
---------------------------------------------------------------------------

--- Safe tostring that handles nil gracefully
--- @param value any
--- @param fallback? string Default ""
--- @return string
function utils.safeString(value, fallback)
    if value == nil then return fallback or '' end
    return tostring(value)
end

--- Safe tonumber that handles nil gracefully
--- @param value any
--- @param fallback? number Default 0
--- @return number
function utils.safeNumber(value, fallback)
    return tonumber(value) or fallback or 0
end

--- Ensure a value is a table (returns empty table if not)
--- @param value any
--- @return table
function utils.ensureTable(value)
    if type(value) == 'table' then return value end
    return {}
end

--- Ensure a value is a string
--- @param value any
--- @return string
function utils.ensureString(value)
    if type(value) == 'string' then return value end
    if value == nil then return '' end
    return tostring(value)
end

--- Ensure a value is a number
--- @param value any
--- @return number
function utils.ensureNumber(value)
    return tonumber(value) or 0
end

---------------------------------------------------------------------------
-- Cooldown system (shared, framework-independent)
---------------------------------------------------------------------------
local cooldowns = {}

--- Check if a cooldown is active
--- @param key string Unique cooldown identifier
--- @return boolean true if cooldown is still active
function utils.isOnCooldown(key)
    local expiry = cooldowns[key]
    if not expiry then return false end
    if GetGameTimer() >= expiry then
        cooldowns[key] = nil
        return false
    end
    return true
end

--- Set a cooldown
--- @param key string Unique cooldown identifier
--- @param durationMs number Cooldown duration in milliseconds
function utils.setCooldown(key, durationMs)
    cooldowns[key] = GetGameTimer() + durationMs
end

--- Clear a cooldown
--- @param key string Unique cooldown identifier
function utils.clearCooldown(key)
    cooldowns[key] = nil
end

---------------------------------------------------------------------------
-- Enum / constant helper
---------------------------------------------------------------------------

--- Create a frozen enum-like table
--- @param values table Array of string values
--- @return table
function utils.enum(values)
    local e = {}
    for _, v in ipairs(values) do
        e[v] = v
    end
    return table.freeze and table.freeze(e) or e
end

---------------------------------------------------------------------------
-- Exports
---------------------------------------------------------------------------

-- Expose the entire utils table as an export for external scripts
exports('GetUtils', function()
    return Bridge.utils
end)
