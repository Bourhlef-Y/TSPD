local spawnedPeds = {}

Citizen.CreateThread(function()
    while true do
        local sleep = 1500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for jobName, data in pairs(Config.Jobs) do
            if data.peds then
                -- Liste des points possibles
                local pedPoints = {
                    'accueil',
                    'vestiaire',
                    'armurerie',
                    'garage',
                    'recruiterPoint',
                    'bossPoint'
                }
                
                -- Parcourir tous les points
                for _, pointName in ipairs(pedPoints) do
                    local pedData = data.peds[pointName]
                    
                    -- Vérifier si le PED existe, est activé et a des coordonnées valides
                    if pedData and pedData.enabled and pedData.coords and pedData.coords.x ~= 0.0 and pedData.coords.y ~= 0.0 then
                        local coords = vector3(pedData.coords.x, pedData.coords.y, pedData.coords.z - 1.0)
                        local dist = #(playerCoords - coords)
                        local pedId = jobName .. "_" .. pointName
                        
                        if dist < 50.0 then
                            if not spawnedPeds[pedId] then
                                SpawnPed(pedId, pedData.model, coords, pedData.coords.w)
                            end
                        else
                            if spawnedPeds[pedId] then
                                DeleteEntity(spawnedPeds[pedId])
                                spawnedPeds[pedId] = nil
                            end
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

        -- Timeout de 5 secondes pour éviter les threads bloqués
        local timeout = 500 -- 500 * 10ms = 5 secondes
        local attempts = 0
        while not HasModelLoaded(hash) and attempts < timeout do
            Citizen.Wait(10)
            attempts = attempts + 1
        end

        -- Si le modèle n'a pas chargé, abandonner
        if not HasModelLoaded(hash) then
            print("^1[TSPD]^7 Timeout: impossible de charger le modèle " .. model)
            return
        end

        -- Vérifier si le ped n'a pas déjà été créé entre temps (async)
        if spawnedPeds[id] then
            SetModelAsNoLongerNeeded(hash)
            return
        end

        local ped = CreatePed(4, hash, coords.x, coords.y, coords.z, heading, false, true)
        SetEntityHeading(ped, heading)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        -- Animation idle
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_COP_IDLE", 0, true)

        spawnedPeds[id] = ped

        -- Libérer le modèle de la mémoire
        SetModelAsNoLongerNeeded(hash)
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
