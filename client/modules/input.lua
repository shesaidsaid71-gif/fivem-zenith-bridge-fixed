if not Bridge then return end

local function fallbackInput(header, inputs)
    local first = inputs[1]
    if not first then return nil end
    
    AddTextEntry('FMMC_KEY_TIP1', header .. " (" .. first.label .. ")")
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", tostring(first.default or ""), "", "", "", 100)
    
    while UpdateOnscreenKeyboard() == 0 do
        Wait(0)
    end
    
    if UpdateOnscreenKeyboard() == 1 then
        local val = GetOnscreenKeyboardResult()
        if first.type == 'number' then
            val = tonumber(val)
        elseif first.type == 'checkbox' then
            val = val == 'true' or val == '1' or val == 'yes'
        end
        return { val }
    end
    return nil
end

local function inputDialog(header, inputs)
    local system = Bridge.ui.input
    
    if system == 'ox_lib' then
        local fields = {}
        for _, field in ipairs(inputs) do
            local oxType = 'input'
            if field.type == 'number' then oxType = 'number'
            elseif field.type == 'select' then oxType = 'select'
            elseif field.type == 'checkbox' then oxType = 'checkbox'
            elseif field.type == 'date' then oxType = 'date'
            elseif field.type == 'color' then oxType = 'color'
            elseif field.type == 'slider' then oxType = 'slider'
            elseif field.type == 'password' then oxType = 'password'
            elseif field.type == 'textarea' then oxType = 'textarea'
            end
            
            fields[#fields + 1] = {
                type = oxType,
                label = field.label,
                description = field.description,
                placeholder = field.placeholder,
                default = field.default,
                min = field.min,
                max = field.max,
                options = field.options,
                required = field.required,
            }
        end
        return exports.ox_lib:inputDialog(header, fields)
    elseif system == 'qb' then
        local qbInputs = {}
        for i, field in ipairs(inputs) do
            local qbType = 'text'
            if field.type == 'number' then qbType = 'number'
            elseif field.type == 'password' then qbType = 'password'
            elseif field.type == 'select' then qbType = 'select'
            elseif field.type == 'checkbox' then qbType = 'checkbox'
            elseif field.type == 'radio' then qbType = 'radio'
            end
            
            local options = nil
            if field.options then
                options = {}
                for _, opt in ipairs(field.options) do
                    options[#options + 1] = {
                        value = opt.value,
                        text = opt.label,
                    }
                end
            end
            
            qbInputs[#qbInputs + 1] = {
                type = qbType,
                name = tostring(i),
                text = field.label,
                isRequired = field.required or false,
                default = field.default,
                options = options,
            }
        end
        
        local qbResult = exports['qb-input']:ShowInput({
            header = header,
            submitText = "Submit",
            inputs = qbInputs
        })
        
        if not qbResult then return nil end
        
        local result = {}
        for i = 1, #inputs do
            local val = qbResult[tostring(i)]
            if inputs[i].type == 'number' then
                val = tonumber(val)
            elseif inputs[i].type == 'checkbox' then
                val = val == 'true' or val == true or val == 1
            end
            result[i] = val
        end
        return result
    else
        return fallbackInput(header, inputs)
    end
end

exports('InputDialog', inputDialog)
