local spawnedPeds = {}

Citizen.CreateThread(function()
    while true do
        local sleep = 1500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for jobName, data in pairs(Config.Jobs) do
            if data.peds then
                -- Accueil
                if data.peds.accueil and data.peds.accueil.coords then
                    local pedData = data.peds.accueil
                    local coords = vector3(pedData.coords.x, pedData.coords.y, pedData.coords.z - 1.0)
                    local dist = #(playerCoords - coords)
                    
                    if dist < 50.0 then
                        if not spawnedPeds[jobName .. "_accueil"] then
                            SpawnPed(jobName .. "_accueil", pedData.model, coords, pedData.coords.w)
                        end
                    else
                        if spawnedPeds[jobName .. "_accueil"] then
                            DeleteEntity(spawnedPeds[jobName .. "_accueil"])
                            spawnedPeds[jobName .. "_accueil"] = nil
                        end
                    end
                end

                -- Armurerie
                if data.peds.armurerie and data.peds.armurerie.coords then
                    local pedData = data.peds.armurerie
                    local coords = vector3(pedData.coords.x, pedData.coords.y, pedData.coords.z - 1.0)
                    local dist = #(playerCoords - coords)
                    
                    if dist < 50.0 then
                        if not spawnedPeds[jobName .. "_armurerie"] then
                            SpawnPed(jobName .. "_armurerie", pedData.model, coords, pedData.coords.w)
                        end
                    else
                        if spawnedPeds[jobName .. "_armurerie"] then
                            DeleteEntity(spawnedPeds[jobName .. "_armurerie"])
                            spawnedPeds[jobName .. "_armurerie"] = nil
                        end
                    end
                end

                -- Garage
                if data.peds.garage and data.peds.garage.coords then
                    local pedData = data.peds.garage
                    local coords = vector3(pedData.coords.x, pedData.coords.y, pedData.coords.z - 1.0)
                    local dist = #(playerCoords - coords)
                    
                    if dist < 50.0 then
                        if not spawnedPeds[jobName .. "_garage"] then
                            SpawnPed(jobName .. "_garage", pedData.model, coords, pedData.coords.w)
                        end
                    else
                        if spawnedPeds[jobName .. "_garage"] then
                            DeleteEntity(spawnedPeds[jobName .. "_garage"])
                            spawnedPeds[jobName .. "_garage"] = nil
                        end
                    end
                end
            end
        end
        
        Citizen.Wait(sleep)
    end
end)

function SpawnPed(id, model, coords, heading)
    Citizen.CreateThread(function()
        local hash = GetHashKey(model)
        RequestModel(hash)
        while not HasModelLoaded(hash) do
            Citizen.Wait(10)
        end

        -- Vérifier si le ped n'a pas déjà été créé entre temps (async)
        if spawnedPeds[id] then return end

        local ped = CreatePed(4, hash, coords.x, coords.y, coords.z, heading, false, true)
        SetEntityHeading(ped, heading)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        
        -- Animation idle
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_COP_IDLE", 0, true)

        spawnedPeds[id] = ped
    end)
end

-- Nettoyage au stop de la ressource
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        for k, ped in pairs(spawnedPeds) do
            DeleteEntity(ped)
        end
    end
end)
