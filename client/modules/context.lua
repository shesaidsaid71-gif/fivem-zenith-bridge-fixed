if not Bridge then return end

local function registerContext(data)
    local system = Bridge.ui.context
    
    if system == 'ox_lib' then
        local oxOptions = {}
        for _, option in ipairs(data.options) do
            oxOptions[#oxOptions + 1] = {
                title = option.title,
                description = option.description,
                icon = option.icon,
                disabled = option.disabled,
                menu = option.menu,
                onSelect = option.onSelect,
                args = option.args,
                metadata = option.metadata,
            }
        end
        exports.ox_lib:registerContext({
            id = data.id,
            title = data.title,
            menu = data.menu,
            options = oxOptions,
        })
    end
end

local function showContext(id)
    local system = Bridge.ui.context
    
    if system == 'ox_lib' then
        exports.ox_lib:showContext(id)
    end
end

local function openContext(data)
    local system = Bridge.ui.context
    
    if system == 'ox_lib' then
        registerContext(data)
        showContext(data.id)
    elseif system == 'qb' then
        local qbOptions = {
            {
                header = data.title,
                isMenuHeader = true,
            }
        }
        
        for _, option in ipairs(data.options) do
            local onSelect = option.onSelect
            local args = option.args
            local event = nil
            
            if onSelect then
                local eventName = "zenith_bridge:client:context_" .. math.random(100000, 999999)
                RegisterNetEvent(eventName, function(receivedArgs)
                    onSelect(receivedArgs)
                end)
                event = eventName
            end
            
            qbOptions[#qbOptions + 1] = {
                header = option.title,
                txt = option.description,
                icon = option.icon,
                disabled = option.disabled,
                params = (event or option.menu) and {
                    event = event or "qb-menu:client:openMenu",
                    args = args or (option.menu and { id = option.menu }),
                } or nil
            }
        end
        exports['qb-menu']:openMenu(qbOptions)
    else
        -- Fallback
        Bridge.debug('Context menu fallback triggered. No compatible UI system active.')
    end
end

local function closeContext()
    local system = Bridge.ui.context
    
    if system == 'ox_lib' then
        exports.ox_lib:hideContext()
    elseif system == 'qb' then
        exports['qb-menu']:closeMenu()
    end
end

exports('RegisterContext', registerContext)
exports('ShowContext', showContext)
exports('OpenContext', openContext)
exports('CloseContext', closeContext)
