if not Bridge then return end

exports('DBQuery', function(query, params)
    return exports.oxmysql:query_async(query, params or {})
end)

exports('DBInsert', function(query, params)
    return exports.oxmysql:insert_async(query, params or {})
end)

exports('DBUpdate', function(query, params)
    return exports.oxmysql:update_async(query, params or {})
end)

exports('DBScalar', function(query, params)
    return exports.oxmysql:scalar_async(query, params or {})
end)
