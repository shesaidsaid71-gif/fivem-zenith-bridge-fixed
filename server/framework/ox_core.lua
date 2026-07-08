if Bridge.framework ~= 'ox_core' then return end

local Adapter = {}

function Adapter.init()
    -- ox_core init
end

local function normalizePlayerData(Player)
    if not Player then return nil end
    
    local jobName = 'unemployed'
    local jobGrade = 0
    local gangName = nil
    local gangGrade = 0

    if Player.groups then
        for group, grade in pairs(Player.groups) do
            if group == 'police' or group == 'ambulance' or group == 'mechanic' or group == 'cardealer' or group == 'taxi' or group == 'unemployed' then
                jobName = group
                jobGrade = grade
            elseif group ~= 'user' and group ~= 'admin' and group ~= 'superadmin' then
                gangName = group
                gangGrade = grade
            end
        end
    end

    local cash = Player.cash or 0
    local bank = Player.bank or 0
    if type(cash) == 'function' then cash = cash() end
    if type(bank) == 'function' then bank = bank() end

    return {
        source = Player.source,
        identifier = tostring(Player.charId or Player.userId or ''),
        name = (Player.firstName and Player.lastName) and (Player.firstName .. ' ' .. Player.lastName) or 'Unknown',
        firstName = Player.firstName or '',
        lastName = Player.lastName or '',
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
            cash = cash,
            bank = bank,
            crypto = 0,
        },
        metadata = Player.metadata or {},
    }
end

function Adapter.getPlayer(source)
    local Player = exports.ox_core:GetPlayer(source)
    return normalizePlayerData(Player)
end

function Adapter.getPlayerByIdentifier(id)
    local Player = exports.ox_core:GetPlayerByCharId(tonumber(id) or id)
    return normalizePlayerData(Player)
end

function Adapter.getPlayers()
    local result = {}
    local players = exports.ox_core:GetPlayers()
    for _, Player in ipairs(players) do
        if type(Player) == 'table' then
            result[Player.source] = normalizePlayerData(Player)
        else
            local pObj = exports.ox_core:GetPlayer(Player)
            if pObj then result[Player] = normalizePlayerData(pObj) end
        end
    end
    return result
end

function Adapter.getPlayerMoney(source, moneyType)
    local Player = exports.ox_core:GetPlayer(source)
    if not Player then return 0 end
    local val = Player[moneyType]
    if type(val) == 'function' then val = val() end
    return val or 0
end

function Adapter.addMoney(source, moneyType, amount, reason)
    local Player = exports.ox_core:GetPlayer(source)
    if not Player then return false end
    if Player.addBalance then
        Player.addBalance(moneyType, amount)
        return true
    end
    if Player.addAccountMoney then
        Player.addAccountMoney(moneyType, amount)
        return true
    end
    return false
end

function Adapter.removeMoney(source, moneyType, amount, reason)
    local Player = exports.ox_core:GetPlayer(source)
    if not Player then return false end
    local balance = Adapter.getPlayerMoney(source, moneyType)
    if balance < amount then return false end
    
    if Player.removeBalance then
        Player.removeBalance(moneyType, amount)
        return true
    end
    if Player.removeAccountMoney then
        Player.removeAccountMoney(moneyType, amount)
        return true
    end
    return false
end

function Adapter.setJob(source, jobName, grade)
    local Player = exports.ox_core:GetPlayer(source)
    if not Player then return false end
    if Player.setGroup then
        Player.setGroup(jobName, grade)
        return true
    end
    return false
end

function Adapter.setGang(source, gangName, grade)
    local Player = exports.ox_core:GetPlayer(source)
    if not Player then return false end
    if Player.setGroup then
        Player.setGroup(gangName, grade)
        return true
    end
    return false
end

function Adapter.getIdentifier(source)
    local Player = exports.ox_core:GetPlayer(source)
    return Player and tostring(Player.charId or Player.userId or '') or ''
end

function Adapter.setMetadata(source, key, value)
    local Player = exports.ox_core:GetPlayer(source)
    if not Player then return end
    if Player.setMeta then
        Player.setMeta(key, value)
    end
end

function Adapter.getMetadata(source, key)
    local Player = exports.ox_core:GetPlayer(source)
    return Player and Player.getMeta and Player.getMeta(key) or nil
end

-- Callbacks
function Adapter.createCallback(name, cb)
    exports.ox_lib:registerCallback(name, function(source, ...)
        local p = promise.new()
        cb(source, function(...)
            p:resolve({...})
        end, ...)
        return table.unpack(Citizen.Await(p))
    end)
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
    exports.ox_inventory:registerHook('createItem', function(payload)
        -- Usable item hook
    end)
end

-- Society Funds
function Adapter.getSocietyMoney(job)
    local money = 0
    local success, err = pcall(function()
        money = exports.ox_inventory:GetAccountBalance('society_' .. job)
    end)
    if success then return money end
    return 0
end

function Adapter.addSocietyMoney(job, amount, reason)
    local success, err = pcall(function()
        return exports.ox_inventory:AddAccountMoney('society_' .. job, amount)
    end)
    return success and true or false
end

function Adapter.removeSocietyMoney(job, amount, reason)
    local success, err = pcall(function()
        return exports.ox_inventory:RemoveAccountMoney('society_' .. job, amount)
    end)
    return success and true or false
end

-- Listen for player loaded
RegisterNetEvent('ox:playerLoaded', function(source, data)
    local src = source
    local player = normalizePlayerData(data)
    if player then
        Bridge.onPlayerLoaded(src, player)
    end
end)

Bridge.registerServerAdapter('ox_core', Adapter)
