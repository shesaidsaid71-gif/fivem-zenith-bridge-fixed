# Installation & Getting Started

This guide walks you through installing `zenith_bridge` and utilizing it inside your scripts.

---

## 💾 Installation

1. Drag and drop the `zenith_bridge` folder into your server's `resources` directory (e.g. `resources/[zenith]/zenith_bridge`).
2. Add the resource name to your `server.cfg`:
   ```cfg
   ensure zenith_bridge
   ```
3. (Optional) Configure convar overrides in your `server.cfg` to control target, inventory, or notifications manually:
   ```cfg
   setr zenith:framework "auto"
   setr zenith:notifications "ox_lib"
   setr zenith:inventory "ox_inventory"
   ```

---

## ⚙️ Adding to Your Resource Manifest

To use the bridge inside your custom script, add it as a dependency in your script's `fxmanifest.lua`:

```lua
dependencies {
    'zenith_bridge'
}
```

By adding the dependency, the server starts resources in the correct order, and all exports will be immediately available.

---

## 🧪 Quick Test Script

Create a `client.lua` file inside your script and add the following test thread:

```lua
CreateThread(function()
    -- Wait for the bridge to initialize
    while not exports.zenith_bridge:IsReady() do Wait(100) end

    local name = exports.zenith_bridge:GetPlayerName()
    local job = exports.zenith_bridge:GetPlayerJob()

    print(string.format("Loaded character: %s with Job: %s", name, job.label))

    -- Send a notification
    exports.zenith_bridge:Notify("Bridge is working!", "success", 5000)
end)
```
