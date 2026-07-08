--[[
    zenith_bridge — shared/locale.lua
    Locale/translation wrapper.

    Provides a simple localization system that works independently of ox_lib locale.
    If ox_lib is available, it delegates to ox_lib's locale system.
    Otherwise, it loads JSON locale files from locales/{lang}.json.
]]

Bridge.locale = {}
local locale = Bridge.locale
local loadedStrings = {}
local currentLang = Config.Locale or 'en'

---------------------------------------------------------------------------
-- Check if ox_lib locale is available
---------------------------------------------------------------------------
local hasOxLib = GetResourceState('ox_lib') == 'started'

---------------------------------------------------------------------------
-- Load locale strings from a JSON file
-- Called only when ox_lib is NOT available
---------------------------------------------------------------------------
local function loadLocaleFile(lang)
    if loadedStrings[lang] then return end

    local path = ('locales/%s.json'):format(lang)
    local raw = LoadResourceFile(Config.ResourceName, path)

    if raw then
        local decoded = json.decode(raw)
        if decoded then
            loadedStrings[lang] = decoded
            Bridge.debug('Locale loaded: ^2%s^0 (%d keys)', lang, Bridge.utils.tableSize(decoded))
        else
            Bridge.debug('^1Failed to parse locale file: %s^0', path)
            loadedStrings[lang] = {}
        end
    else
        Bridge.debug('^3Locale file not found: %s (this is normal if using ox_lib locale)^0', path)
        loadedStrings[lang] = {}
    end
end

---------------------------------------------------------------------------
-- Translate a key to the current locale
---------------------------------------------------------------------------

--- Get a translated string by key, with optional format arguments.
--- Falls back to the key itself if no translation is found.
--- @param key string The locale key (e.g. "notify_success")
--- @param ... any Format arguments (passed to string.format)
--- @return string
function locale.t(key, ...)
    -- If ox_lib is available and has loaded locale data, use it
    if hasOxLib and lib and lib.locale then
        local ok, result = pcall(lib.locale, key, ...)
        if ok and result then
            return result
        end
    end

    -- Fallback: use our own loaded strings
    if not loadedStrings[currentLang] then
        loadLocaleFile(currentLang)
    end

    local str = loadedStrings[currentLang] and loadedStrings[currentLang][key]

    if not str then
        -- Try English as fallback
        if currentLang ~= 'en' then
            if not loadedStrings['en'] then
                loadLocaleFile('en')
            end
            str = loadedStrings['en'] and loadedStrings['en'][key]
        end
    end

    if not str then
        return key -- Return the raw key as a last resort
    end

    -- Apply format arguments if provided
    local args = { ... }
    if #args > 0 then
        local ok, result = pcall(string.format, str, ...)
        if ok then return result end
    end

    return str
end

--- Set the active language
--- @param lang string Language code (e.g. "en", "es", "de")
function locale.setLang(lang)
    currentLang = lang or 'en'
    Bridge.debug('Locale set to: ^2%s^0', currentLang)
end

--- Get the active language
--- @return string
function locale.getLang()
    return currentLang
end

--- Add or override locale strings at runtime
--- @param lang string Language code
--- @param strings table Key-value pairs of translations
function locale.addStrings(lang, strings)
    if not loadedStrings[lang] then
        loadedStrings[lang] = {}
    end
    Bridge.utils.merge(loadedStrings[lang], strings)
    Bridge.debug('Added %d locale strings for: ^2%s^0', Bridge.utils.tableSize(strings), lang)
end

---------------------------------------------------------------------------
-- Pre-load the configured locale
---------------------------------------------------------------------------
if not hasOxLib then
    loadLocaleFile(currentLang)
    if currentLang ~= 'en' then
        loadLocaleFile('en') -- Always load English as fallback
    end
end

---------------------------------------------------------------------------
-- Exports
---------------------------------------------------------------------------

--- Translate a key
exports('Translate', function(key, ...)
    return locale.t(key, ...)
end)

--- Set the active language
exports('SetLocale', function(lang)
    locale.setLang(lang)
end)

--- Get the active language
exports('GetLocale', function()
    return locale.getLang()
end)
