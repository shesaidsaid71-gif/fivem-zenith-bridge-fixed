if Bridge.framework ~= 'standalone' then return end

local Adapter = {}
local playerData = {
    source = GetPlayerServerId(PlayerId()),
    identifier = 'standalone',
    name = 'Standalone Player',
    firstName = 'Standalone',
    lastName = 'Player',
    job = { name = 'unemployed', label = 'Unemployed', grade = 0, gradeLabel = 'Unemployed', onDuty = true },
    gang = nil,
    money = { cash = 0, bank = 0, crypto = 0 },
    metadata = {}
}

function Adapter.init()
    -- Standalone doesn't load/unload
end

function Adapter.getPlayerData()
    return playerData
end

function Adapter.getPlayerJob()
    return playerData.job
end

function Adapter.getPlayerGang()
    return playerData.gang
end

function Adapter.getPlayerName()
    return playerData.name
end

function Adapter.getPlayerIdentifier()
    return playerData.identifier
end

function Adapter.getPlayerMoney(moneyType)
    return playerData.money[moneyType] or 0
end

function Adapter.getPlayerMetadata(key)
    return playerData.metadata[key]
end

function Adapter.isPlayerDead()
    return IsEntityDead(PlayerPedId())
end

function Adapter.isPlayerLoaded()
    return true
end

function Adapter.hasJob(jobName, minGrade)
    if playerData.job.name ~= jobName then return false end
    if minGrade and playerData.job.grade < minGrade then return false end
    return true
end

function Adapter.hasGang(gangName, minGrade)
    return false
end

function Adapter.hasItem(itemName, amount)
    return false
end

Bridge.registerClientAdapter('standalone', Adapter)
