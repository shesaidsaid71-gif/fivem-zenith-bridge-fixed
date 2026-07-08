if Bridge.framework ~= 'qbox' then return end

local Adapter = {}

function Adapter.init()
    -- qbox uses exports directly
end

local function normalizePlayerData(Player)
    if not Player then return nil end
    local data = Player.PlayerData
    return {
        source = data.source,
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

function Adapter.getPlayer(source)
    local Player = exports.qbx_core:GetPlayer(source)
    return normalizePlayerData(Player)
end

function Adapter.getPlayerByIdentifier(id)
    local Player = exports.qbx_core:GetPlayerByCitizenId(id)
    return normalizePlayerData(Player)
end

function Adapter.getPlayers()
    local result = {}
    local players = exports.qbx_core:GetQBPlayers() or exports.qbx_core:GetPlayers()
    for src, Player in pairs(players) do
        if type(Player) == 'table' then
            result[src] = normalizePlayerData(Player)
        else
            local pObj = exports.qbx_core:GetPlayer(Player)
            if pObj then result[Player] = normalizePlayerData(pObj) end
        end
    end
    return result
end

function Adapter.getPlayerMoney(source, moneyType)
    local Player = exports.qbx_core:GetPlayer(source)
    return Player and Player.Functions.GetMoney(moneyType) or 0
end

function Adapter.addMoney(source, moneyType, amount, reason)
    local Player = exports.qbx_core:GetPlayer(source)
    return Player and Player.Functions.AddMoney(moneyType, amount, reason or '') or false
end

function Adapter.removeMoney(source, moneyType, amount, reason)
    local Player = exports.qbx_core:GetPlayer(source)
    return Player and Player.Functions.RemoveMoney(moneyType, amount, reason or '') or false
end

function Adapter.setJob(source, jobName, grade)
    local Player = exports.qbx_core:GetPlayer(source)
    return Player and Player.Functions.SetJob(jobName, grade) or false
end

function Adapter.setGang(source, gangName, grade)
    local Player = exports.qbx_core:GetPlayer(source)
    return Player and Player.Functions.SetGang(gangName, grade) or false
end

function Adapter.getIdentifier(source)
    local Player = exports.qbx_core:GetPlayer(source)
    return Player and Player.PlayerData.citizenid or ''
end

function Adapter.setMetadata(source, key, value)
    local Player = exports.qbx_core:GetPlayer(source)
    if not Player then return end
    Player.Functions.SetMetaData(key, value)
end

function Adapter.getMetadata(source, key)
    local Player = exports.qbx_core:GetPlayer(source)
    return Player and Player.Functions.GetMetaData(key)
end

-- Callbacks
function Adapter.createCallback(name, cb)
    local success, err = pcall(function()
        exports.ox_lib:registerCallback(name, function(source, ...)
            local p = promise.new()
            cb(source, function(...)
                p:resolve({...})
            end, ...)
            return table.unpack(Citizen.Await(p))
        end)
    end)
    
    if not success then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.CreateCallback(name, function(source, reply, ...)
            cb(source, reply, ...)
        end)
    end
end

-- Inventory Helpers
function Adapter.addItem(source, item, amount, metadata, slot)
    return exports.ox_inventory:AddItem(source, item, amount, metadata, slot)
end

function Adapter.removeItem(source, item, amount, metadata, slot)
    return exports.ox_inventory:RemoveItem(source, item, amount, metadata, slot)
end

function Adapter.getItemCount(source, item)
    return exports.ox_inventory:GetItemCount(source, item)
end

function Adapter.hasItem(source, item, amount)
    local count = Adapter.getItemCount(source, item)
    return count >= (amount or 1)
end

function Adapter.registerUsableItem(name, cb)
    local QBCore = exports['qb-core']:GetCoreObject()
    QBCore.Functions.CreateUseableItem(name, function(source, item)
        cb(source, item)
    end)
end

-- Society Funds
function Adapter.getSocietyMoney(job)
    local money = 0
    local success, err = pcall(function()
        money = exports.qbx_management:GetGroupFund(job)
    end)
    if success then return money end

    success, err = pcall(function()
        money = exports['qb-banking']:GetAccountBalance(job)
    end)
    if success then return money end

    success, err = pcall(function()
        money = exports['qb-management']:GetAccount(job)
    end)
    return success and money or 0
end

function Adapter.addSocietyMoney(job, amount, reason)
    local success, err = pcall(function()
        exports.qbx_management:AddGroupFund(job, amount)
        return true
    end)
    if success then return true end

    success, err = pcall(function()
        return exports['qb-banking']:AddMoney(job, amount, reason or '')
    end)
    if success then return true end

    success, err = pcall(function()
        exports['qb-management']:AddMoney(job, amount)
        return true
    end)
    return success and true or false
end

function Adapter.removeSocietyMoney(job, amount, reason)
    local success, err = pcall(function()
        exports.qbx_management:RemoveGroupFund(job, amount)
        return true
    end)
    if success then return true end

    success, err = pcall(function()
        return exports['qb-banking']:RemoveMoney(job, amount, reason or '')
    end)
    if success then return true end

    success, err = pcall(function()
        exports['qb-management']:RemoveMoney(job, amount)
        return true
    end)
    return success and true or false
end

-- Listen for player loaded
RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    local src = source
    local player = Adapter.getPlayer(src)
    if player then
        Bridge.onPlayerLoaded(src, player)
    end
end)

Bridge.registerServerAdapter('qbox', Adapter)
