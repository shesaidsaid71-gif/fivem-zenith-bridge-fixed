if not Bridge then return end

exports('GetSocietyMoney', function(job)
    if not Bridge.server or not Bridge.server.getSocietyMoney then return 0 end
    return Bridge.server.getSocietyMoney(job)
end)

exports('AddSocietyMoney', function(job, amount, reason)
    if not Bridge.server or not Bridge.server.addSocietyMoney then return false end
    return Bridge.server.addSocietyMoney(job, amount, reason)
end)

exports('RemoveSocietyMoney', function(job, amount, reason)
    if not Bridge.server or not Bridge.server.removeSocietyMoney then return false end
    return Bridge.server.removeSocietyMoney(job, amount, reason)
end)
