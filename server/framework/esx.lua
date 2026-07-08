if Bridge.framework ~= 'esx' then return end

local Adapter = {}
local ESX = nil

function Adapter.init()
    ESX = exports['es_extended']:getSharedObject()
end

local function normalizePlayerData(xPlayer)
    if not xPlayer then return nil end
    
    local accounts = xPlayer.getAccounts() or {}
    local cash = 0
    local bank = 0
    for _, acc in ipairs(accounts) do
        if acc.name == 'money' then
            cash = acc.money
        elseif acc.name == 'bank' then
            bank = acc.money
        end
    end

    local name = 'Unknown'
    local success, err = pcall(function()
        name = xPlayer.getName()
    end)
    if not success or name == '' then
        local firstName = xPlayer.get('firstName') or ''
        local lastName = xPlayer.get('lastName') or ''
        name = firstName .. ' ' .. lastName
        if name == ' ' then name = 'Unknown' end
    end

    local firstName = xPlayer.get('firstName') or ''
    local lastName = xPlayer.get('lastName') or ''

    local job = xPlayer.getJob() or {}
    local metadata = {}
    pcall(function()
        metadata = xPlayer.getMeta() or xPlayer.get('metadata') or {}
    end)

    return {
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        name = name,
        firstName = firstName,
        lastName = lastName,
        job = {
            name = job.name or 'unemployed',
            label = job.label or 'Unemployed',
            grade = job.grade or 0,
            gradeLabel = job.grade_label or 'Unemployed',
            onDuty = true,
        },
        gang = nil,
        money = {
            cash = cash,
            bank = bank,
            crypto = 0,
        },
        metadata = type(metadata) == 'table' and metadata or {},
    }
end

function Adapter.getPlayer(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    return normalizePlayerData(xPlayer)
end

function Adapter.getPlayerByIdentifier(id)
    local xPlayer = ESX.GetPlayerFromIdentifier(id)
    return normalizePlayerData(xPlayer)
end

function Adapter.getPlayers()
    local result = {}
    local players = ESX.GetExtendedPlayers() or ESX.GetPlayers()
    for _, Player in ipairs(players) do
        if type(Player) == 'table' then
            result[Player.source] = normalizePlayerData(Player)
        else
            local xPlayer = ESX.GetPlayerFromId(Player)
            if xPlayer then result[Player] = normalizePlayerData(xPlayer) end
        end
    end
    return result
end

function Adapter.getPlayerMoney(source, moneyType)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return 0 end
    local target = moneyType == 'cash' and 'money' or moneyType
    local account = xPlayer.getAccount(target)
    return account and account.money or 0
end

function Adapter.addMoney(source, moneyType, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    local target = moneyType == 'cash' and 'money' or moneyType
    xPlayer.addAccountMoney(target, amount)
    return true
end

function Adapter.removeMoney(source, moneyType, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    local target = moneyType == 'cash' and 'money' or moneyType
    local account = xPlayer.getAccount(target)
    if not account or account.money < amount then return false end
    xPlayer.removeAccountMoney(target, amount)
    return true
end

function Adapter.setJob(source, jobName, grade)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    xPlayer.setJob(jobName, grade)
    return true
end

function Adapter.setGang(source, gangName, grade)
    return false
end

function Adapter.getIdentifier(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    return xPlayer and xPlayer.identifier or ''
end

function Adapter.setMetadata(source, key, value)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    pcall(function()
        if xPlayer.setMeta then
            xPlayer.setMeta(key, value)
        else
            xPlayer.set(key, value)
        end
    end)
end

function Adapter.getMetadata(source, key)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return nil end
    local val = nil
    pcall(function()
        if xPlayer.getMeta then
            val = xPlayer.getMeta(key)
        else
            val = xPlayer.get(key)
        end
    end)
    return val
end

-- Callbacks
function Adapter.createCallback(name, cb)
    ESX.RegisterServerCallback(name, function(source, reply, ...)
        cb(source, reply, ...)
    end)
end

-- Inventory Helpers
function Adapter.addItem(source, item, amount, metadata, slot)
    local inv = Bridge.ui.inventory
    if inv == 'ox_inventory' then
        return exports.ox_inventory:AddItem(source, item, amount, metadata, slot)
    else
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return false end
        xPlayer.addInventoryItem(item, amount)
        return true
    end
end

function Adapter.removeItem(source, item, amount, metadata, slot)
    local inv = Bridge.ui.inventory
    if inv == 'ox_inventory' then
        return exports.ox_inventory:RemoveItem(source, item, amount, metadata, slot)
    else
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return false end
        xPlayer.removeInventoryItem(item, amount)
        return true
    end
end

function Adapter.getItemCount(source, item)
    local inv = Bridge.ui.inventory
    if inv == 'ox_inventory' then
        return exports.ox_inventory:GetItemCount(source, item)
    else
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return 0 end
        local invItem = xPlayer.getInventoryItem(item)
        return invItem and invItem.count or 0
    end
end

function Adapter.hasItem(source, item, amount)
    local count = Adapter.getItemCount(source, item)
    return count >= (amount or 1)
end

function Adapter.registerUsableItem(name, cb)
    ESX.RegisterUsableItem(name, function(source)
        local src = type(source) == 'table' and source.source or source
        cb(src)
    end)
end

-- Society Funds (uses esx_addonaccount)
function Adapter.getSocietyMoney(job)
    local p = promise.new()
    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. job, function(account)
        p:resolve(account and account.money or 0)
    end)
    return Citizen.Await(p)
end

function Adapter.addSocietyMoney(job, amount, reason)
    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. job, function(account)
        if account then
            account.addMoney(amount)
        end
    end)
    return true
end

function Adapter.removeSocietyMoney(job, amount, reason)
    local p = promise.new()
    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. job, function(account)
        if account and account.money >= amount then
            account.removeMoney(amount)
            p:resolve(true)
        else
            p:resolve(false)
        end
    end)
    return Citizen.Await(p)
end

-- Listen for player loaded
RegisterNetEvent('esx:playerLoaded', function(source, xPlayer)
    local src = source
    local player = normalizePlayerData(xPlayer)
    if player then
        Bridge.onPlayerLoaded(src, player)
    end
end)

Bridge.registerServerAdapter('esx', Adapter)
