--[[
    zenith_bridge — Adapter Interface Contract

    This file documents the REQUIRED and OPTIONAL methods that every
    framework adapter must implement. It does NOT run — it serves as
    documentation and a reference for adapter authors.

    ═══════════════════════════════════════════════════════════════════
    NAMING CONVENTION:
        client/framework/{name}.lua   → Client-side adapter
        server/framework/{name}.lua   → Server-side adapter

    SELF-REGISTRATION:
        Each adapter file checks if Bridge.framework matches its name.
        If it matches, it calls Bridge.registerClientAdapter(name, adapter)
        or Bridge.registerServerAdapter(name, adapter).

        If it does NOT match, the file returns immediately (no-op).
        This way ALL adapter files are loaded via glob, but only the
        correct one activates.

    PATTERN:
        -- client/framework/qbox.lua
        if Bridge.framework ~= 'qbox' then return end

        local Adapter = {}

        function Adapter.init()
            -- called once when bridge starts
        end

        function Adapter.getPlayerData()
            -- return normalized player data
        end

        -- ... implement all required methods ...

        Bridge.registerClientAdapter('qbox', Adapter)
    ═══════════════════════════════════════════════════════════════════


    ┌─────────────────────────────────────────────────────────────────┐
    │                    CLIENT ADAPTER INTERFACE                      │
    └─────────────────────────────────────────────────────────────────┘

    REQUIRED METHODS (client):
    ──────────────────────────

    Adapter.init()
        Called once when the bridge activates this adapter.
        Use this to:
        - Cache the framework core object
        - Register framework event listeners
        - Set up player data caching

    Adapter.getPlayerData() → table
        Returns the normalized player data table:
        {
            source = number,
            identifier = string,
            name = string,
            firstName = string,
            lastName = string,
            job = { name, label, grade, gradeLabel, onDuty },
            gang = { name, label, grade, gradeLabel } or nil,
            money = { cash, bank, crypto },
            metadata = table,
        }

    Adapter.getPlayerJob() → table
        Returns: { name, label, grade, gradeLabel, onDuty }

    Adapter.getPlayerGang() → table|nil
        Returns: { name, label, grade, gradeLabel } or nil

    Adapter.getPlayerName() → string
        Returns character full name (first + last)

    Adapter.getPlayerIdentifier() → string
        Returns persistent unique ID (CitizenID, identifier, etc.)

    Adapter.getPlayerMoney(moneyType: string) → number
        moneyType: "cash", "bank", "crypto"

    Adapter.getPlayerMetadata(key: string) → any
        Returns a metadata value by key

    Adapter.isPlayerDead() → boolean

    Adapter.isPlayerLoaded() → boolean

    Adapter.hasJob(jobName: string, minGrade?: number) → boolean

    Adapter.hasGang(gangName: string, minGrade?: number) → boolean

    Adapter.hasItem(itemName: string, amount?: number) → boolean


    OPTIONAL METHODS (client):
    ──────────────────────────

    Adapter.onPlayerLoaded(cb: function)
        Register a callback for when the player data is first available.
        Called by the bridge to set up the playerLoaded event.

    Adapter.onPlayerUnloaded(cb: function)
        Register a callback for when the player logs out / unloads.

    Adapter.onJobUpdate(cb: function(oldJob, newJob))
        Register a callback for job changes.

    Adapter.onGangUpdate(cb: function(oldGang, newGang))
        Register a callback for gang changes.

    Adapter.onMoneyUpdate(cb: function(moneyType, oldAmount, newAmount))
        Register a callback for money changes.

    Adapter.getVehicleProperties(vehicle: number) → table
        Get vehicle mods/colors/etc. in the framework's format.

    Adapter.setVehicleProperties(vehicle: number, props: table)
        Apply vehicle properties.


    ┌─────────────────────────────────────────────────────────────────┐
    │                    SERVER ADAPTER INTERFACE                      │
    └─────────────────────────────────────────────────────────────────┘

    REQUIRED METHODS (server):
    ──────────────────────────

    Adapter.init()
        Called once when the bridge activates this adapter.

    Adapter.getPlayer(source: number) → table|nil
        Returns normalized player data (same shape as client).

    Adapter.getPlayerByIdentifier(id: string) → table|nil
        Lookup by CitizenID / identifier.

    Adapter.getPlayers() → table
        Returns all online players as normalized data.

    Adapter.getPlayerMoney(source: number, moneyType: string) → number

    Adapter.addMoney(source: number, moneyType: string, amount: number, reason?: string) → boolean

    Adapter.removeMoney(source: number, moneyType: string, amount: number, reason?: string) → boolean

    Adapter.setJob(source: number, jobName: string, grade: number) → boolean

    Adapter.setGang(source: number, gangName: string, grade: number) → boolean

    Adapter.getIdentifier(source: number) → string

    Adapter.setMetadata(source: number, key: string, value: any)

    Adapter.getMetadata(source: number, key: string) → any


    OPTIONAL METHODS (server):
    ──────────────────────────

    Adapter.createCallback(name: string, cb: function)
        Register a server-side callback.
        If not implemented, the bridge falls back to its own event-based system.

    Adapter.addItem(source, item, amount, metadata?, slot?) → boolean
    Adapter.removeItem(source, item, amount, metadata?, slot?) → boolean
    Adapter.getItemCount(source, item) → number
    Adapter.hasItem(source, item, amount?) → boolean
    Adapter.registerUsableItem(name, cb)

    Adapter.getSocietyMoney(job) → number
    Adapter.addSocietyMoney(job, amount, reason?) → boolean
    Adapter.removeSocietyMoney(job, amount, reason?) → boolean

]]
