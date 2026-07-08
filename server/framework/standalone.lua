if Bridge.framework ~= 'standalone' then return end

local Adapter = {}
local players = {}

function Adapter.init()
    -- Nothing to do for standalone
end

function Adapter.getPlayer(source)
    if not players[source] then
        -- Create a dummy player data on demand
        players[source] = {
            source = source,
            identifier = 'standalone_' .. source,
            name = GetPlayerName(source) or 'Standalone Player',
            firstName = 'Standalone',
            lastName = 'Player',
            job = { name = 'unemployed', label = 'Unemployed', grade = 0, gradeLabel = 'Unemployed', onDuty = true },
            gang = nil,
            money = { cash = 0, bank = 0, crypto = 0 },
            metadata = {}
        }
    end
    return players[source]
end

function Adapter.getPlayerByIdentifier(id)
    for _, player in pairs(players) do
        if player.identifier == id then
            return player
        end
    end
    return nil
end

function Adapter.getPlayers()
    local result = {}
    local activePlayers = GetPlayers()
    for _, srcStr in ipairs(activePlayers) do
        local src = tonumber(srcStr)
        result[src] = Adapter.getPlayer(src)
    end
    return result
end

function Adapter.getPlayerMoney(source, moneyType)
    local player = Adapter.getPlayer(source)
    return player and player.money[moneyType] or 0
end

function Adapter.addMoney(source, moneyType, amount, reason)
    local player = Adapter.getPlayer(source)
    if not player then return false end
    player.money[moneyType] = (player.money[moneyType] or 0) + amount
    return true
end

function Adapter.removeMoney(source, moneyType, amount, reason)
    local player = Adapter.getPlayer(source)
    if not player then return false end
    local current = player.money[moneyType] or 0
    if current < amount then return false end
    player.money[moneyType] = current - amount
    return true
end

function Adapter.setJob(source, jobName, grade)
    local player = Adapter.getPlayer(source)
    if not player then return false end
    player.job.name = jobName
    player.job.grade = grade
    return true
end

function Adapter.setGang(source, gangName, grade)
    local player = Adapter.getPlayer(source)
    if not player then return false end
    if not gangName then
        player.gang = nil
    else
        player.gang = { name = gangName, grade = grade, label = gangName, gradeLabel = tostring(grade) }
    end
    return true
end

function Adapter.getIdentifier(source)
    local player = Adapter.getPlayer(source)
    return player and player.identifier or ''
end

function Adapter.setMetadata(source, key, value)
    local player = Adapter.getPlayer(source)
    if not player then return end
    player.metadata[key] = value
end

function Adapter.getMetadata(source, key)
    local player = Adapter.getPlayer(source)
    return player and player.metadata[key] or nil
end

Bridge.registerServerAdapter('standalone', Adapter)
