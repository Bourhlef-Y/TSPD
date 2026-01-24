-- Callback NUI pour demander un véhicule (SÉCURISÉ - validation serveur)
RegisterNUICallback('spawnVehicle', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false

    local vehicleModel = data.model or ""
    local jobName = PlayerData.job and PlayerData.job.name or ""

    if vehicleModel == "" or jobName == "" then
        ESX.ShowNotification("~r~Erreur: données invalides")
        cb('ok')
        return
    end

    -- Envoyer la demande au serveur pour validation
    -- Le serveur vérifiera le job et si le véhicule est autorisé
    TriggerServerEvent('myJobSystem:requestVehicleSpawn', vehicleModel, jobName)
    cb('ok')
end)

-- Handler pour recevoir la confirmation de spawn du serveur
RegisterNetEvent('myJobSystem:spawnVehicleConfirmed')
AddEventHandler('myJobSystem:spawnVehicleConfirmed', function(vehicleModel, spawnPoint)
    if not vehicleModel or not spawnPoint then
        ESX.ShowNotification("~r~Erreur lors du spawn du véhicule")
        return
    end

    local model = GetHashKey(vehicleModel)

    -- Spawn le véhicule et téléporter le joueur dedans
    ESX.Game.SpawnVehicle(model, vector3(spawnPoint.x, spawnPoint.y, spawnPoint.z), spawnPoint.w or 0.0, function(vehicle)
        if vehicle and vehicle ~= 0 then
            TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
            SetVehicleHasBeenOwnedByPlayer(vehicle, true)
            ESX.ShowNotification("~g~Véhicule sorti")
        else
            ESX.ShowNotification("~r~Erreur lors du spawn du véhicule")
        end
    end)
end)