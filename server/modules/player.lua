if not Bridge then return end

-- Exports
exports('GetPlayer', function(source)
    if not Bridge.server then return nil end
    return Bridge.server.getPlayer(source)
end)

exports('GetPlayerByIdentifier', function(id)
    if not Bridge.server then return nil end
    return Bridge.server.getPlayerByIdentifier(id)
end)

exports('GetPlayers', function()
    if not Bridge.server then return {} end
    return Bridge.server.getPlayers()
end)

exports('GetPlayerMoney', function(source, moneyType)
    if not Bridge.server then return 0 end
    return Bridge.server.getPlayerMoney(source, moneyType or 'cash')
end)

exports('AddMoney', function(source, moneyType, amount, reason)
    if not Bridge.server then return false end
    return Bridge.server.addMoney(source, moneyType or 'cash', amount, reason)
end)

exports('RemoveMoney', function(source, moneyType, amount, reason)
    if not Bridge.server then return false end
    return Bridge.server.removeMoney(source, moneyType or 'cash', amount, reason)
end)

exports('SetJob', function(source, jobName, grade)
    if not Bridge.server then return false end
    return Bridge.server.setJob(source, jobName, grade)
end)

exports('SetGang', function(source, gangName, grade)
    if not Bridge.server then return false end
    return Bridge.server.setGang(source, gangName, grade)
end)

exports('GetIdentifier', function(source)
    if not Bridge.server then return '' end
    return Bridge.server.getIdentifier(source)
end)

exports('SetMetadata', function(source, key, value)
    if not Bridge.server then return end
    Bridge.server.setMetadata(source, key, value)
end)

exports('GetMetadata', function(source, key)
    if not Bridge.server then return nil end
    return Bridge.server.getMetadata(source, key)
end)

-- Event listeners for job / gang updates on server
CreateThread(function()
    while not Bridge.ready do Wait(100) end
    
    local fw = Bridge.framework

    if fw == 'qbcore' or fw == 'qbox' then
        RegisterNetEvent('QBCore:Server:OnJobUpdate', function(source, job)
            local src = source
            local oldJob = {}
            local newJob = {
                name = job.name or 'unemployed',
                label = job.label or 'Unemployed',
                grade = job.grade and job.grade.level or 0,
                gradeLabel = job.grade and job.grade.name or 'Unemployed',
                onDuty = job.onduty or false,
            }
            TriggerEvent('zenith_bridge:server:jobUpdated', src, oldJob, newJob)
        end)

        RegisterNetEvent('QBCore:Server:OnGangUpdate', function(source, gang)
            local src = source
            local oldGang = {}
            local newGang = (gang.name and gang.name ~= 'none') and {
                name = gang.name,
                label = gang.label or '',
                grade = gang.grade and gang.grade.level or 0,
                gradeLabel = gang.grade and gang.grade.name or '',
            } or nil
            TriggerEvent('zenith_bridge:server:gangUpdated', src, oldGang, newGang)
        end)
        
    elseif fw == 'esx' then
        RegisterNetEvent('esx:setJob', function(source, job)
            local src = source
            local oldJob = {}
            local newJob = {
                name = job.name or 'unemployed',
                label = job.label or 'Unemployed',
                grade = job.grade or 0,
                gradeLabel = job.grade_label or 'Unemployed',
                onDuty = true,
            }
            TriggerEvent('zenith_bridge:server:jobUpdated', src, oldJob, newJob)
        end)
        
    elseif fw == 'ox_core' then
        RegisterNetEvent('ox:setGroup', function(source, name, grade)
            local src = source
            if name == 'police' or name == 'ambulance' or name == 'mechanic' or name == 'cardealer' or name == 'taxi' or name == 'unemployed' then
                local oldJob = {}
                local newJob = {
                    name = name,
                    label = name:sub(1,1):upper() .. name:sub(2),
                    grade = grade,
                    gradeLabel = 'Grade ' .. grade,
                    onDuty = true,
                }
                TriggerEvent('zenith_bridge:server:jobUpdated', src, oldJob, newJob)
            else
                local oldGang = {}
                local newGang = {
                    name = name,
                    label = name:sub(1,1):upper() .. name:sub(2),
                    grade = grade,
                    gradeLabel = 'Grade ' .. grade,
                }
                TriggerEvent('zenith_bridge:server:gangUpdated', src, oldGang, newGang)
            end
        end)
    end
end)
