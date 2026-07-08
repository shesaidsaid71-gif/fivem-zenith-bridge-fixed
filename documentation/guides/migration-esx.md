# Migrating from ESX to Zenith Bridge

This guide maps common `es_extended` (ESX Legacy) patterns to their unified `zenith_bridge` equivalents.

---

## 1. Shared Object Retrieval

**ESX:**
```lua
local ESX = exports['es_extended']:getSharedObject()
```

**Zenith Bridge:**
Not required! Public functions are directly exported.

---

## 2. Player Data (Client)

**ESX:**
```lua
local PlayerData = ESX.GetPlayerData()
local jobName = PlayerData.job.name
```

**Zenith Bridge:**
```lua
local PlayerData = exports.zenith_bridge:GetPlayerData()
local jobName = exports.zenith_bridge:GetPlayerJob().name
```

---

## 3. Player Methods (Server)

**ESX:**
```lua
local xPlayer = ESX.GetPlayerFromId(source)
xPlayer.addAccountMoney("bank", 100)
local identifier = xPlayer.getIdentifier()
```

**Zenith Bridge:**
```lua
exports.zenith_bridge:AddMoney(source, "bank", 100, "reason")
local identifier = exports.zenith_bridge:GetIdentifier(source)
```

---

## 4. Notifications

**ESX:**
```lua
ESX.ShowNotification("Message", "info")
```

**Zenith Bridge:**
```lua
exports.zenith_bridge:Notify("Message", "info")
```

---

## 5. Callbacks

**ESX (Client):**
```lua
ESX.TriggerServerCallback("my_event", function(result)
    -- handle result
end, arg1)
```

**Zenith Bridge (Client):**
```lua
exports.zenith_bridge:TriggerCallback("my_event", function(result)
    -- handle result
end, arg1)

-- OR Sync blocking version:
local result = exports.zenith_bridge:TriggerCallbackSync("my_event", arg1)
```

---

## 6. Events

**ESX:**
* `esx:playerLoaded`
* `esx:setJob`

**Zenith Bridge:**
* `zenith_bridge:client:playerLoaded`
* `zenith_bridge:client:jobUpdated` (passes `{ old = {...}, new = {...} }`)
