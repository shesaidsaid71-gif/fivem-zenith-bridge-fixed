if not Bridge then return end

local isDrawing = false
local drawMessage = ""

local function startFallbackDraw(message)
    drawMessage = message
    if isDrawing then return end
    isDrawing = true
    CreateThread(function()
        while isDrawing do
            SetTextFont(4)
            SetTextScale(0.45, 0.45)
            SetTextColour(255, 255, 255, 255)
            SetTextEntry("STRING")
            AddTextComponentString(drawMessage)
            DrawText(0.175, 0.8) -- Bottom left of screen
            Wait(0)
        end
    end)
end

local function showDrawText(message, position)
    position = position or 'left'
    local system = Bridge.ui.drawtext
    
    if system == 'ox_lib' then
        -- Map positions
        local oxPos = 'left-center'
        if position == 'top' then
            oxPos = 'top-center'
        elseif position == 'right' then
            oxPos = 'right-center'
        end
        exports.ox_lib:showTextUI(message, { position = oxPos })
    elseif system == 'qb' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.DrawText(message, position)
    else
        startFallbackDraw(message)
    end
end

local function hideDrawText()
    local system = Bridge.ui.drawtext
    
    if system == 'ox_lib' then
        exports.ox_lib:hideTextUI()
    elseif system == 'qb' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.HideText()
    else
        isDrawing = false
    end
end

exports('ShowDrawText', showDrawText)
exports('HideDrawText', hideDrawText)
