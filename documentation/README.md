# Zenith Bridge — Getting Started

`zenith_bridge` is a universal FiveM framework bridge / abstraction layer that unifies Qbox, QBCore, ESX Legacy, ox_core, and standalone modes into a single, cohesive API.

By using `zenith_bridge`, you can write your resources once and deploy them on any server without changing a single line of framework code.

---

## 🏗️ Supported Frameworks & Priorities
1. **Qbox** (`qbx_core`) — Priority 1 (highest)
2. **QBCore** (`qb-core`) — Priority 2
3. **ESX Legacy** (`es_extended`) — Priority 3
4. **ox_core** (`ox_core`) — Priority 4
5. **Standalone** — Priority 5 (lowest)

---

## 🛠️ Unified API Usage

All public functions are exposed via **exports**.

### Client Exports

#### Player Data
```lua
-- Returns the full normalized player data table
local playerData = exports.zenith_bridge:GetPlayerData()

-- Returns the job table: { name, label, grade, gradeLabel, onDuty }
local job = exports.zenith_bridge:GetPlayerJob()

-- Returns the gang table (or nil): { name, label, grade, gradeLabel }
local gang = exports.zenith_bridge:GetPlayerGang()

-- Returns character full name
local charName = exports.zenith_bridge:GetPlayerName()
```

#### UI & Interaction
```lua
-- Display notification
exports.zenith_bridge:Notify("Hello World!", "success", 5000)

-- Progress Bar (blocking thread)
local completed = exports.zenith_bridge:ProgressBar({
    duration = 3000,
    label = "Searching...",
    canCancel = true,
    disable = { move = true, car = true }
})
```

#### Server Callbacks
```lua
-- Triggers a server-side callback asynchronously
exports.zenith_bridge:TriggerCallback("my_resource:getSomething", function(result)
    print("Received result:", result)
end, arg1, arg2)

-- Blocks the current thread and returns the result synchronously
local result = exports.zenith_bridge:TriggerCallbackSync("my_resource:getSomething", arg1, arg2)
```

---

### Server Exports

#### Player Actions
```lua
-- Add cash to player
exports.zenith_bridge:AddMoney(source, "cash", 500, "Bonus reward")

-- Get player's persistent unique identifier
local cid = exports.zenith_bridge:GetIdentifier(source)

-- Set job
exports.zenith_bridge:SetJob(source, "police", 1)
```

#### Society Funds
```lua
-- Get society balance
local balance = exports.zenith_bridge:GetSocietyMoney("police")

-- Add money to society
exports.zenith_bridge:AddSocietyMoney("police", 1000, "Assets seized")
```

---

## 📂 Project Structure
- `config.lua` — convar-based config overrides for UI/interaction systems
- `client/framework/` & `server/framework/` — framework-specific adapters
- `client/modules/` & `server/modules/` — unified export APIs
- `client/helpers/` — loaders, ped, prop, blip, and screen effect helpers
