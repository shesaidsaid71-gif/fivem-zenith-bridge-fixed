if Bridge.framework ~= 'qbcore' then return end

local Adapter = {}
local QBCore = nil

function Adapter.init()
    QBCore = exports['qb-core']:GetCoreObject()
end

local function normalizePlayerData(data)
    if not data or not next(data) then return {} end
    return {
        source = GetPlayerServerId(PlayerId()),
        identifier = data.citizenid,
        name = (data.charinfo and (data.charinfo.firstname .. ' ' .. data.charinfo.lastname)) or 'Unknown',
        firstName = data.charinfo and data.charinfo.firstname or '',
        lastName = data.charinfo and data.charinfo.lastname or '',
        job = {
            name = data.job and data.job.name or 'unemployed',
            label = data.job and data.job.label or 'Unemployed',
            grade = data.job and data.job.grade and data.job.grade.level or 0,
            gradeLabel = data.job and data.job.grade and data.job.grade.name or 'Unemployed',
            onDuty = data.job and data.job.onduty or false,
        },
        gang = (data.gang and data.gang.name and data.gang.name ~= 'none') and {
            name = data.gang.name,
            label = data.gang.label or '',
            grade = data.gang.grade and data.gang.grade.level or 0,
            gradeLabel = data.gang.grade and data.gang.grade.name or '',
        } or nil,
        money = {
            cash = data.money and data.money.cash or 0,
            bank = data.money and data.money.bank or 0,
            crypto = data.money and data.money.crypto or 0,
        },
        metadata = data.metadata or {},
    }
end

function Adapter.getPlayerData()
    local data = QBCore.Functions.GetPlayerData()
    return normalizePlayerData(data)
end

function Adapter.getPlayerJob()
    local data = QBCore.Functions.GetPlayerData()
    if not data or not data.job then
        return { name = 'unemployed', label = 'Unemployed', grade = 0, gradeLabel = 'Unemployed', onDuty = false }
    end
    return {
        name = data.job.name or 'unemployed',
        label = data.job.label or 'Unemployed',
        grade = data.job.grade and data.job.grade.level or 0,
        gradeLabel = data.job.grade and data.job.grade.name or 'Unemployed',
        onDuty = data.job.onduty or false,
    }
end

function Adapter.getPlayerGang()
    local data = QBCore.Functions.GetPlayerData()
    if not data or not data.gang or data.gang.name == 'none' then return nil end
    return {
        name = data.gang.name,
        label = data.gang.label or '',
        grade = data.gang.grade and data.gang.grade.level or 0,
        gradeLabel = data.gang.grade and data.gang.grade.name or '',
    }
end

function Adapter.getPlayerName()
    local data = QBCore.Functions.GetPlayerData()
    if not data or not data.charinfo then return 'Unknown' end
    return data.charinfo.firstname .. ' ' .. data.charinfo.lastname
end

function Adapter.getPlayerIdentifier()
    local data = QBCore.Functions.GetPlayerData()
    return data and data.citizenid or ''
end

function Adapter.getPlayerMoney(moneyType)
    local data = QBCore.Functions.GetPlayerData()
    return data and data.money and data.money[moneyType] or 0
end

function Adapter.getPlayerMetadata(key)
    local data = QBCore.Functions.GetPlayerData()
    return data and data.metadata and data.metadata[key]
end

function Adapter.isPlayerDead()
    local data = QBCore.Functions.GetPlayerData()
    return data and (data.metadata and (data.metadata.isdead or data.metadata.inlaststand)) or false
end

function Adapter.isPlayerLoaded()
    return LocalPlayer.state.isLoggedIn or false
end

function Adapter.hasJob(jobName, minGrade)
    local job = Adapter.getPlayerJob()
    if job.name ~= jobName then return false end
    if minGrade and job.grade < minGrade then return false end
    return true
end

function Adapter.hasGang(gangName, minGrade)
    local gang = Adapter.getPlayerGang()
    if not gang or gang.name ~= gangName then return false end
    if minGrade and gang.grade < minGrade then return false end
    return true
end

function Adapter.hasItem(itemName, amount)
    local inv = Bridge.ui.inventory
    if inv == 'ox_inventory' then
        return exports.ox_inventory:Search('count', itemName) >= (amount or 1)
    elseif inv == 'qb-inventory' then
        local hasItem = false
        local success, err = pcall(function()
            hasItem = exports['qb-inventory']:HasItem(itemName, amount)
        end)
        if success then return hasItem end
        success, err = pcall(function()
            hasItem = QBCore.Functions.HasItem(itemName, amount)
        end)
        if success then return hasItem end
    end
    return false
end

function Adapter.onPlayerLoaded(cb)
    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
        cb()
    end)
end

function Adapter.onPlayerUnloaded(cb)
    RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
        cb()
    end)
end

function Adapter.onJobUpdate(cb)
    RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
        local data = QBCore.Functions.GetPlayerData()
        local oldJob = {
            name = data.job and data.job.name or 'unemployed',
            label = data.job and data.job.label or 'Unemployed',
            grade = data.job and data.job.grade and data.job.grade.level or 0,
            gradeLabel = data.job and data.job.grade and data.job.grade.name or 'Unemployed',
            onDuty = data.job and data.job.onduty or false,
        }
        local newJob = {
            name = job.name or 'unemployed',
            label = job.label or 'Unemployed',
            grade = job.grade and job.grade.level or 0,
            gradeLabel = job.grade and job.grade.name or 'Unemployed',
            onDuty = job.onduty or false,
        }
        cb(oldJob, newJob)
    end)
end

function Adapter.onGangUpdate(cb)
    RegisterNetEvent('QBCore:Client:OnGangUpdate', function(gang)
        local data = QBCore.Functions.GetPlayerData()
        local oldGang = (data.gang and data.gang.name and data.gang.name ~= 'none') and {
            name = data.gang.name,
            label = data.gang.label or '',
            grade = data.gang.grade and data.gang.grade.level or 0,
            gradeLabel = data.gang.grade and data.gang.grade.name or '',
        } or nil
        local newGang = (gang.name and gang.name ~= 'none') and {
            name = gang.name,
            label = gang.label or '',
            grade = gang.grade and gang.grade.level or 0,
            gradeLabel = gang.grade and gang.grade.name or '',
        } or nil
        cb(oldGang, newGang)
    end)
end

Bridge.registerClientAdapter('qbcore', Adapter)
