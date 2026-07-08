if not Bridge then return end

local function fallbackSkillCheck(difficulty)
    local pass = false
    local waitTime = 2000
    
    if type(difficulty) == 'table' then
        waitTime = difficulty.duration or 2000
    elseif difficulty == 'medium' then
        waitTime = 1500
    elseif difficulty == 'hard' then
        waitTime = 1000
    end
    
    local startTime = GetGameTimer()
    local targetTime = startTime + math.random(1000, 3000)
    
    while GetGameTimer() < targetTime do
        SetTextFont(4)
        SetTextScale(0.5, 0.5)
        SetTextColour(255, 255, 255, 255)
        SetTextEntry("STRING")
        AddTextComponentString("GET READY...")
        DrawText(0.45, 0.45)
        
        if IsControlJustPressed(0, 38) then
            return false
        end
        Wait(0)
    end
    
    PlaySoundFrontend(-1, "GO", "HUD_MINI_GAME_SOUNDS", 1)
    
    local pressDeadline = GetGameTimer() + waitTime
    while GetGameTimer() < pressDeadline do
        SetTextFont(4)
        SetTextScale(0.6, 0.6)
        SetTextColour(0, 255, 0, 255)
        SetTextEntry("STRING")
        AddTextComponentString("PRESS ~g~E~w~ NOW!")
        DrawText(0.45, 0.45)
        
        if IsControlJustPressed(0, 38) then
            pass = true
            break
        end
        Wait(0)
    end
    
    if pass then
        PlaySoundFrontend(-1, "Challenge_Passed", "HUD_AWARDS", 1)
    else
        PlaySoundFrontend(-1, "Screen_Flash", "WastedSounds", 1)
    end
    return pass
end

local function skillCheck(difficulty, keys)
    local system = Bridge.ui.skillcheck
    
    if system == 'ox_lib' then
        -- Map simple presets to ox_lib difficulty arrays if needed
        local oxDifficulty = difficulty
        if difficulty == 'easy' then
            oxDifficulty = {'easy', 'easy'}
        elseif difficulty == 'medium' then
            oxDifficulty = {'medium', 'medium'}
        elseif difficulty == 'hard' then
            oxDifficulty = {'hard', 'hard'}
        end
        
        return exports.ox_lib:skillCheck(oxDifficulty, keys or {'e'})
    elseif system == 'qb' then
        local qbLock = false
        local success, err = pcall(function()
            local p = promise.new()
            exports['qb-lock']:StartLockPick(function(result)
                p:resolve(result)
            end)
            qbLock = Citizen.Await(p)
        end)
        if success then return qbLock end
        return fallbackSkillCheck(difficulty)
    else
        return fallbackSkillCheck(difficulty)
    end
end

exports('SkillCheck', skillCheck)
