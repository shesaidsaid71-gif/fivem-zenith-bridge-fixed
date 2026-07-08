if not Bridge then return end

exports('GetItemCount', function(source, item)
    if not Bridge.server or not Bridge.server.getItemCount then return 0 end
    return Bridge.server.getItemCount(source, item)
end)

exports('HasItem', function(source, item, amount)
    if not Bridge.server or not Bridge.server.hasItem then return false end
    return Bridge.server.hasItem(source, item, amount or 1)
end)

exports('AddItem', function(source, item, amount, metadata, slot)
    if not Bridge.server or not Bridge.server.addItem then return false end
    return Bridge.server.addItem(source, item, amount or 1, metadata, slot)
end)

exports('RemoveItem', function(source, item, amount, metadata, slot)
    if not Bridge.server or not Bridge.server.removeItem then return false end
    return Bridge.server.removeItem(source, item, amount or 1, metadata, slot)
end)

exports('RegisterUsableItem', function(name, cb)
    if not Bridge.server or not Bridge.server.registerUsableItem then return end
    Bridge.server.registerUsableItem(name, cb)
end)
