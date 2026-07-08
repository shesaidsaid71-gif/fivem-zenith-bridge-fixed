if Bridge.framework ~= 'ox_core' then return end

local Adapter = {}

function Adapter.init()
    -- ox_core init
end

local function normalizePlayerData(data)
    if not data or not next(data) then return {} end
    
    local jobName = 'unemployed'
    local jobGrade = 0
    local gangName = nil
    local gangGrade = 0

    if data.groups then
        for group, grade in pairs(data.groups) do
            if group == 'police' or group == 'ambulance' or group == 'mechanic' or group == 'cardealer' or group == 'taxi' or group == 'unemployed' then
                jobName = group
                jobGrade = grade
            elseif group ~= 'user' and group ~= 'admin' and group ~= 'superadmin' then
                gangName = group
                gangGrade = grade
            end
        end
    end

    return {
        source = GetPlayerServerId(PlayerId()),
        identifier = tostring(data.charId or data.userId or ''),
        name = (data.firstName and data.lastName) and (data.firstName .. ' ' .. data.lastName) or 'Unknown',
        firstName = data.firstName or '',
        lastName = data.lastName or '',
        job = {
            name = jobName,
            label = jobName:sub(1,1):upper() .. jobName:sub(2),
            grade = jobGrade,
            gradeLabel = 'Grade ' .. jobGrade,
            onDuty = true
        },
        gang = gangName and {
            name = gangName,
            label = gangName:sub(1,1):upper() .. gangName:sub(2),
            grade = gangGrade,
            gradeLabel = 'Grade ' .. gangGrade,
        } or nil,
        money = {
            cash = data.cash or 0,
            bank = data.bank or 0,
            crypto = 0,
        },
        metadata = data.metadata or {},
    }
end

function Adapter.getPlayerData()
    local data = exports.ox_core:GetPlayerData()
    return normalizePlayerData(data)
end

function Adapter.getPlayerJob()
    local data = Adapter.getPlayerData()
    return data.job
end

function Adapter.getPlayerGang()
    local data = Adapter.getPlayerData()
    return data.gang
end

function Adapter.getPlayerName()
    local data = exports.ox_core:GetPlayerData()
    if not data then return 'Unknown' end
    return (data.firstName and data.lastName) and (data.firstName .. ' ' .. data.lastName) or 'Unknown'
end

function Adapter.getPlayerIdentifier()
    local data = exports.ox_core:GetPlayerData()
    return data and tostring(data.charId or data.userId or '') or ''
end

function Adapter.getPlayerMoney(moneyType)
    local data = exports.ox_core:GetPlayerData()
    if not data then return 0 end
    return data[moneyType] or 0
end

function Adapter.getPlayerMetadata(key)
    local data = exports.ox_core:GetPlayerData()
    return data and data.metadata and data.metadata[key]
end

function Adapter.isPlayerDead()
    local data = exports.ox_core:GetPlayerData()
    return data and data.isDead or false
end

function Adapter.isPlayerLoaded()
    return exports.ox_core:IsPlayerLoaded() or false
end

function Adapter.hasJob(jobName, minGrade)
    local data = exports.ox_core:GetPlayerData()
    if not data or not data.groups then return false end
    local grade = data.groups[jobName]
    if not grade then return false end
    if minGrade and grade < minGrade then return false end
    return true
end

function Adapter.hasGang(gangName, minGrade)
    local data = exports.ox_core:GetPlayerData()
    if not data or not data.groups then return false end
    local grade = data.groups[gangName]
    if not grade then return false end
    if minGrade and grade < minGrade then return false end
    return true
end

function Adapter.hasItem(itemName, amount)
    return exports.ox_inventory:Search('count', itemName) >= (amount or 1)
end

function Adapter.onPlayerLoaded(cb)
    RegisterNetEvent('ox:playerLoaded', function(data)
        cb(normalizePlayerData(data))
    end)
end

function Adapter.onPlayerUnloaded(cb)
    RegisterNetEvent('ox:playerLogout', function()
        cb()
    end)
end

function Adapter.onJobUpdate(cb)
    RegisterNetEvent('ox:setGroup', function(name, grade)
        local oldJob = Adapter.getPlayerJob()
        Wait(0)
        local newJob = Adapter.getPlayerJob()
        cb(oldJob, newJob)
    end)
end

Bridge.registerClientAdapter('ox_core', Adapter)
