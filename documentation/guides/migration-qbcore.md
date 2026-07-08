# Migrating from QBCore to Zenith Bridge

This guide maps common `qb-core` patterns to their unified `zenith_bridge` equivalents.

---

## 1. Core Object Retrieval

**QBCore:**
```lua
local QBCore = exports['qb-core']:GetCoreObject()
```

**Zenith Bridge:**
Not required! Public functions are directly exported.

---

## 2. Player Data (Client)

**QBCore:**
```lua
local PlayerData = QBCore.Functions.GetPlayerData()
local jobName = PlayerData.job.name
local cash = PlayerData.money.cash
```

**Zenith Bridge:**
```lua
local PlayerData = exports.zenith_bridge:GetPlayerData()
local jobName = exports.zenith_bridge:GetPlayerJob().name
local cash = exports.zenith_bridge:GetPlayerMoney("cash")
```

---

## 3. Player Methods (Server)

**QBCore:**
```lua
local Player = QBCore.Functions.GetPlayer(source)
Player.Functions.AddMoney("cash", 100)
local cid = Player.PlayerData.citizenid
```

**Zenith Bridge:**
```lua
exports.zenith_bridge:AddMoney(source, "cash", 100, "reason")
local cid = exports.zenith_bridge:GetIdentifier(source)
```

---

## 4. Notifications

**QBCore:**
```lua
QBCore.Functions.Notify("Message", "success")
```

**Zenith Bridge:**
```lua
exports.zenith_bridge:Notify("Message", "success")
```

---

## 5. Callbacks

**QBCore (Client):**
```lua
QBCore.Functions.TriggerCallback("my_event", function(result)
    -- handle result
end, arg1)
```

**Zenith Bridge (Client):**
```lua
exports.zenith_bridge:TriggerCallback("my_event", function(result)
    -- handle result
end, arg1)

-- OR Block the thread (Sync version):
local result = exports.zenith_bridge:TriggerCallbackSync("my_event", arg1)
```

---

## 6. Events

**QBCore:**
* `QBCore:Client:OnPlayerLoaded`
* `QBCore:Client:OnJobUpdate`

**Zenith Bridge:**
* `zenith_bridge:client:playerLoaded`
* `zenith_bridge:client:jobUpdated` (passes `{ old = {...}, new = {...} }`)
