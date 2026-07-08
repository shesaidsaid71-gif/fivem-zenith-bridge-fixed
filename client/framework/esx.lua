if Bridge.framework ~= 'esx' then return end

local Adapter = {}
local ESX = nil

function Adapter.init()
    ESX = exports['es_extended']:getSharedObject()
end

local function normalizePlayerData(data)
    if not data or not next(data) then return {} end
    local cash = 0
    local bank = 0
    if data.accounts then
        for _, acc in ipairs(data.accounts) do
            if acc.name == 'money' then
                cash = acc.money
            elseif acc.name == 'bank' then
                bank = acc.money
            end
        end
    end

    local firstName = data.firstName or ''
    local lastName = data.lastName or ''
    local fullName = data.name or (firstName .. ' ' .. lastName)
    if fullName == '' or fullName == ' ' then
        fullName = 'Unknown'
    end

    return {
        source = GetPlayerServerId(PlayerId()),
        identifier = data.identifier,
        name = fullName,
        firstName = firstName,
        lastName = lastName,
        job = {
            name = data.job and data.job.name or 'unemployed',
            label = data.job and data.job.label or 'Unemployed',
            grade = data.job and data.job.grade or 0,
            gradeLabel = data.job and data.job.grade_label or 'Unemployed',
            onDuty = true,
        },
        gang = nil,
        money = {
            cash = cash,
            bank = bank,
            crypto = 0,
        },
        metadata = data.metadata or {},
    }
end

function Adapter.getPlayerData()
    local data = ESX.GetPlayerData()
    return normalizePlayerData(data)
end

function Adapter.getPlayerJob()
    local data = ESX.GetPlayerData()
    if not data or not data.job then
        return { name = 'unemployed', label = 'Unemployed', grade = 0, gradeLabel = 'Unemployed', onDuty = true }
    end
    return {
        name = data.job.name or 'unemployed',
        label = data.job.label or 'Unemployed',
        grade = data.job.grade or 0,
        gradeLabel = data.job.grade_label or 'Unemployed',
        onDuty = true,
    }
end

function Adapter.getPlayerGang()
    return nil
end

function Adapter.getPlayerName()
    local data = ESX.GetPlayerData()
    if not data then return 'Unknown' end
    local firstName = data.firstName or ''
    local lastName = data.lastName or ''
    local name = data.name or (firstName .. ' ' .. lastName)
    if name == '' or name == ' ' then return 'Unknown' end
    return name
end

function Adapter.getPlayerIdentifier()
    local data = ESX.GetPlayerData()
    return data and data.identifier or ''
end

function Adapter.getPlayerMoney(moneyType)
    local data = ESX.GetPlayerData()
    if not data or not data.accounts then return 0 end
    local target = moneyType == 'cash' and 'money' or moneyType
    for _, acc in ipairs(data.accounts) do
        if acc.name == target then
            return acc.money
        end
    end
    return 0
end

function Adapter.getPlayerMetadata(key)
    local data = ESX.GetPlayerData()
    return data and data.metadata and data.metadata[key]
end

function Adapter.isPlayerDead()
    local isDead = false
    local data = ESX.GetPlayerData()
    if data and data.metadata and data.metadata.isDead then
        isDead = data.metadata.isDead
    else
        isDead = IsEntityDead(PlayerPedId())
    end
    return isDead
end

function Adapter.isPlayerLoaded()
    return ESX.IsPlayerLoaded()
end

function Adapter.hasJob(jobName, minGrade)
    local job = Adapter.getPlayerJob()
    if job.name ~= jobName then return false end
    if minGrade and job.grade < minGrade then return false end
    return true
end

function Adapter.hasGang(gangName, minGrade)
    return false
end

function Adapter.hasItem(itemName, amount)
    local inv = Bridge.ui.inventory
    if inv == 'ox_inventory' then
        return exports.ox_inventory:Search('count', itemName) >= (amount or 1)
    else
        local data = ESX.GetPlayerData()
        if not data or not data.inventory then return false end
        for _, item in ipairs(data.inventory) do
            if item.name == itemName then
                return item.count >= (amount or 1)
            end
        end
    end
    return false
end

-- Events/Callbacks
function Adapter.onPlayerLoaded(cb)
    RegisterNetEvent('esx:playerLoaded', function(xPlayer)
        cb(normalizePlayerData(xPlayer))
    end)
end

function Adapter.onPlayerUnloaded(cb)
    RegisterNetEvent('esx:onPlayerLogout', function()
        cb()
    end)
end

function Adapter.onJobUpdate(cb)
    RegisterNetEvent('esx:setJob', function(job)
        local data = ESX.GetPlayerData()
        local oldJob = {
            name = data.job and data.job.name or 'unemployed',
            label = data.job and data.job.label or 'Unemployed',
            grade = data.job and data.job.grade or 0,
            gradeLabel = data.job and data.job.grade_label or 'Unemployed',
            onDuty = true,
        }
        local newJob = {
            name = job.name or 'unemployed',
            label = job.label or 'Unemployed',
            grade = job.grade or 0,
            gradeLabel = job.grade_label or 'Unemployed',
            onDuty = true,
        }
        cb(oldJob, newJob)
    end)
end

-- Vehicle Properties Wrapper (ESX legacy game functions)
function Adapter.getVehicleProperties(vehicle)
    return ESX.Game.GetVehicleProperties(vehicle)
end

function Adapter.setVehicleProperties(vehicle, props)
    ESX.Game.SetVehicleProperties(vehicle, props)
end

Bridge.registerClientAdapter('esx', Adapter)
