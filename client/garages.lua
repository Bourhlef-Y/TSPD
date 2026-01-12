RegisterNUICallback('spawnVehicle', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    
    local jobName = PlayerData.job.name
    if not Config.Jobs[jobName] or not Config.Jobs[jobName].garage or not Config.Jobs[jobName].garage.spawn then
        ESX.ShowNotification("~r~Aucun garage configuré pour ce job")
        cb('ok')
        return
    end
    
    local model = GetHashKey(data.model)
    local garageConfig = Config.Jobs[jobName].garage
    local spawn = garageConfig.spawnPoint or garageConfig.spawn
    
    -- Spawn le véhicule et téléporter le joueur dedans
    ESX.Game.SpawnVehicle(model, vector3(spawn.x, spawn.y, spawn.z), spawn.w or 0.0, function(vehicle)
        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
        SetVehicleHasBeenOwnedByPlayer(vehicle, true)
        ESX.ShowNotification("~g~Véhicule sorti")
    end)
    
    cb('ok')
end)