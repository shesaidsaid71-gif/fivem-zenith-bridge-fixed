# Writing Adapters for New Frameworks

`zenith_bridge` uses a modular strategy pattern. If you want to support a custom framework, you can write a dedicated client/server adapter without modifying any existing modules.

---

## 1. Naming & Path Conventions
Place your framework adapters inside:
* **Client:** `client/framework/{framework_name}.lua`
* **Server:** `server/framework/{framework_name}.lua`

Your framework name should match what is detected by `shared/init.lua`.

---

## 2. Self-Registration Pattern

Your adapter file must check if it is active at the top and return if it isn't. At the bottom, call the registration export to load the adapter methods.

### Client Example:
```lua
-- client/framework/my_custom_framework.lua
if Bridge.framework ~= 'my_custom_framework' then return end

local Adapter = {}

function Adapter.init()
    -- Cache core object, setup events
end

function Adapter.getPlayerData()
    -- Return normalized table
end

-- Implement all client methods from shared/adapter_interface.lua...

Bridge.registerClientAdapter('my_custom_framework', Adapter)
```

---

## 3. Normalized Data Contracts

All adapters must return player tables in the exact same format.

```lua
{
    source = number,
    identifier = string, -- persistent database identifier
    name = string,       -- first + last name
    firstName = string,
    lastName = string,
    job = {
        name = string,
        label = string,
        grade = number,
        gradeLabel = string,
        onDuty = boolean,
    },
    gang = {             -- optional (can be nil)
        name = string,
        label = string,
        grade = number,
        gradeLabel = string,
    },
    money = {
        cash = number,
        bank = number,
        crypto = number,
    },
    metadata = table,
}
```
