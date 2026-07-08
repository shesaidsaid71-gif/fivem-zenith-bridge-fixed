# Zenith Bridge — API Reference (Client & Server)

This document contains the complete list of exports exposed by `zenith_bridge`.

---

## 🌎 Shared Exports

### GetFramework
* **Type:** Client / Server
* **Returns:** `string` (`"qbox"`, `"qbcore"`, `"esx"`, `"ox_core"`, `"standalone"`)
```lua
local framework = exports.zenith_bridge:GetFramework()
```

### IsReady
* **Type:** Client / Server
* **Returns:** `boolean`
```lua
local isReady = exports.zenith_bridge:IsReady()
```

---

## 👤 Client Exports (Player)

### GetPlayerData
* **Returns:** `table` (Normalized player data)
```lua
local data = exports.zenith_bridge:GetPlayerData()
```

### GetPlayerJob
* **Returns:** `table` (`{ name, label, grade, gradeLabel, onDuty }`)
```lua
local job = exports.zenith_bridge:GetPlayerJob()
```

### GetPlayerGang
* **Returns:** `table|nil` (`{ name, label, grade, gradeLabel }`)
```lua
local gang = exports.zenith_bridge:GetPlayerGang()
```

### GetPlayerMoney
* **Params:** `moneyType` (`"cash" | "bank" | "crypto"`)
* **Returns:** `number`
```lua
local balance = exports.zenith_bridge:GetPlayerMoney("cash")
```

### IsPlayerDead
* **Returns:** `boolean`
```lua
local isDead = exports.zenith_bridge:IsPlayerDead()
```

---

## 👤 Server Exports (Player)

### GetPlayer
* **Params:** `source` (number)
* **Returns:** `table|nil`
```lua
local player = exports.zenith_bridge:GetPlayer(source)
```

### AddMoney
* **Params:** `source` (number), `moneyType` (string), `amount` (number), `reason` (string)
* **Returns:** `boolean`
```lua
local success = exports.zenith_bridge:AddMoney(source, "cash", 100, "Daily reward")
```

### RemoveMoney
* **Params:** `source` (number), `moneyType` (string), `amount` (number), `reason` (string)
* **Returns:** `boolean`
```lua
local success = exports.zenith_bridge:RemoveMoney(source, "bank", 50, "Store purchase")
```

---

## 📦 Server Exports (Inventory)

### AddItem
* **Params:** `source` (number), `item` (string), `amount` (number), `metadata` (table?), `slot` (number?)
* **Returns:** `boolean`
```lua
local added = exports.zenith_bridge:AddItem(source, "sandwich", 1)
```

### RemoveItem
* **Params:** `source` (number), `item` (string), `amount` (number), `metadata` (table?), `slot` (number?)
* **Returns:** `boolean`
```lua
local removed = exports.zenith_bridge:RemoveItem(source, "sandwich", 1)
```

### GetItemCount
* **Params:** `source` (number), `item` (string)
* **Returns:** `number`
```lua
local count = exports.zenith_bridge:GetItemCount(source, "sandwich")
```

---

## 🛡️ Server Exports (Society)

### GetSocietyMoney
* **Params:** `job` (string)
* **Returns:** `number`
```lua
local balance = exports.zenith_bridge:GetSocietyMoney("police")
```

### AddSocietyMoney
* **Params:** `job` (string), `amount` (number), `reason` (string?)
* **Returns:** `boolean`
```lua
local success = exports.zenith_bridge:AddSocietyMoney("police", 500, "Fines paid")
```
