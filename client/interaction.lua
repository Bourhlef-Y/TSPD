-- Menu radial d'interaction X (Agnostic - configuré par job dans Config.Jobs)
local isRadialMenuOpen = false

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        -- Détection de la touche X (73)
        if IsControlJustReleased(0, 73) then
            if isRadialMenuOpen then
                -- Si ouvert, on ferme
                SetNuiFocus(false, false)
                SetNuiFocusKeepInput(false)
                isRadialMenuOpen = false
                isMenuOpen = false
                SendNUIMessage({ action = "closeRadialMenu" })
            elseif not isMenuOpen then
                -- Si fermé (et aucun autre menu ouvert), on ouvre
                local jobName = PlayerData.job and PlayerData.job.name
                if jobName and Config.Jobs[jobName] and Config.Jobs[jobName].actions then
                    local jobData = Config.Jobs[jobName]
                    SetNuiFocus(true, true)
                    SetNuiFocusKeepInput(true) -- Permet le déplacement
                    isRadialMenuOpen = true
                    isMenuOpen = true
                    SendNUIMessage({ 
                        action = "openRadialMenu", 
                        actions = jobData.actions,
                        color = jobData.color
                    })
                end
            end
        end
        
        -- Si le menu radial est ouvert, désactiver certaines actions (tirer, viser, etc.)
        if isRadialMenuOpen then
            DisableControlAction(0, 1, true) -- LookLeftRight
            DisableControlAction(0, 2, true) -- LookUpDown
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 25, true) -- Aim
            DisableControlAction(0, 142, true) -- MeleeAttackAlternate
            DisableControlAction(0, 106, true) -- VehicleMouseControlOverride
        end
    end
end)

-- Callback pour fermer le menu radial (via ECHAP ou autre méthode NUI)
RegisterNUICallback('closeRadialMenu', function(data, cb)
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    isMenuOpen = false
    isRadialMenuOpen = false
    cb('ok')
end)

-- Callback pour exécuter une action du menu radial
RegisterNUICallback('executeAction', function(data, cb)
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    isMenuOpen = false
    isRadialMenuOpen = false
    
    local action = data.action
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    -- Trouver le joueur le plus proche
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer(playerCoords)
    local closestPed = nil
    local closestPedDist = 3.0 -- Rayon max pour les peds

    -- Si aucun joueur proche, chercher un PNJ
    if closestPlayer == -1 or closestDistance > 3.0 then
        local peds = ESX.Game.GetPeds(true) -- Récupère tous les peds (exclut le joueur lui-même si bien configuré)
        local minDetails = nil
        
        for _, ped in pairs(peds) do
            if not IsPedAPlayer(ped) then
                local pedCoords = GetEntityCoords(ped)
                local dist = #(playerCoords - pedCoords)
                if dist < closestPedDist then
                    closestPed = ped
                    closestPedDist = dist
                end
            end
        end
    end

    -- LOGIQUE D'ACTION
    if closestPlayer ~= -1 and closestDistance < 3.0 then
        -- CIBLE : JOUEUR (Logique Serveur)
        if action == "handcuff" then
            TriggerServerEvent('myJobSystem:handcuff', GetPlayerServerId(closestPlayer))
        elseif action == "search" then
            TriggerServerEvent('myJobSystem:search', GetPlayerServerId(closestPlayer))
            ESX.ShowNotification("~b~Fouille en cours...")
        elseif action == "escort" then
            TriggerServerEvent('myJobSystem:escort', GetPlayerServerId(closestPlayer))
            ESX.ShowNotification("~b~Escorte du joueur")
        elseif action == "put_in_vehicle" then
            TriggerServerEvent('myJobSystem:putInVehicle', GetPlayerServerId(closestPlayer))
        elseif action == "out_the_vehicle" then
            TriggerServerEvent('myJobSystem:outOfTheVehicle', GetPlayerServerId(closestPlayer))
        elseif action == "identity_card" then
            TriggerServerEvent('myJobSystem:identityCard', GetPlayerServerId(closestPlayer))
        elseif action == "fine" then
            ESX.UI.Menu.Open('dialog', GetCurrentResourceName(), 'billing', {
                title = "Montant de l'amende"
            }, function(data, menu)
                local amount = tonumber(data.value)
                if amount == nil or amount < 0 then
                    ESX.ShowNotification('Montant invalide')
                else
                    menu.close()
                    TriggerServerEvent('esx_billing:sendBill', GetPlayerServerId(closestPlayer), 'society_police', 'Police', amount)
                end
            end, function(data, menu)
                menu.close()
            end)
        end
    elseif closestPed then
        -- CIBLE : PNJ (Logique Locale pour test)
        if action == "handcuff" then
            RequestAnimDict("mp_arresting")
            while not HasAnimDictLoaded("mp_arresting") do Citizen.Wait(10) end
            TaskPlayAnim(closestPed, "mp_arresting", "idle", 8.0, -8, -1, 49, 0, 0, 0, 0)
            SetEnableHandcuffs(closestPed, true)
            ESX.ShowNotification("~y~PNJ menotté")
        elseif action == "search" then
            ESX.ShowNotification("~y~Vous fouillez le PNJ... (Rien trouvé)")
        elseif action == "escort" then
            if IsEntityAttached(closestPed) then
                DetachEntity(closestPed, true, false)
                ESX.ShowNotification("~y~PNJ lâché")
            else
                AttachEntityToEntity(closestPed, playerPed, 11816, 0.54, 0.54, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
                ESX.ShowNotification("~y~PNJ escorté")
            end
        elseif action == "put_in_vehicle" then
            local vehicle = ESX.Game.GetVehicleInDirection()
            if not vehicle then
                local coords = GetEntityCoords(playerPed)
                if IsAnyVehicleNearPoint(coords, 5.0) then
                    vehicle = GetClosestVehicle(coords, 5.0, 0, 71)
                end
            end
            
            if vehicle and DoesEntityExist(vehicle) then
                local maxSeats, freeSeat = GetVehicleMaxNumberOfPassengers(vehicle)
                for i=maxSeats-1, 0, -1 do
                    if IsVehicleSeatFree(vehicle, i) then
                        freeSeat = i
                        break
                    end
                end
                if freeSeat then
                    TaskWarpPedIntoVehicle(closestPed, vehicle, freeSeat)
                    ESX.ShowNotification("~y~PNJ mis dans le véhicule")
                end
            end
        elseif action == "out_the_vehicle" then
            if IsPedInAnyVehicle(closestPed, false) then
                TaskLeaveVehicle(closestPed, GetVehiclePedIsIn(closestPed, false), 0)
                ESX.ShowNotification("~y~PNJ sorti du véhicule")
            end
        elseif action == "identity_card" then
            ESX.ShowNotification("~y~Identité PNJ: Inconnue")
        elseif action == "fine" then
            ESX.ShowNotification("~y~Impossible de mettre une amende à un PNJ")
        end
    else
        ESX.ShowNotification("~r~Aucune cible à proximité")
    end
    
    cb('ok')
end)

-- Événements clients pour les actions (reçus du serveur)
RegisterNetEvent('myJobSystem:putInVehicle')
AddEventHandler('myJobSystem:putInVehicle', function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    
    if IsAnyVehicleNearPoint(coords, 5.0) then
        local vehicle = GetClosestVehicle(coords, 5.0, 0, 71)
        if DoesEntityExist(vehicle) then
            local maxSeats, freeSeat = GetVehicleMaxNumberOfPassengers(vehicle)

            for i=maxSeats - 1, 0, -1 do
                if IsVehicleSeatFree(vehicle, i) then
                    freeSeat = i
                    break
                end
            end

            if freeSeat then
                TaskWarpPedIntoVehicle(playerPed, vehicle, freeSeat)
            end
        end
    end
end)

RegisterNetEvent('myJobSystem:outOfTheVehicle')
AddEventHandler('myJobSystem:outOfTheVehicle', function()
    local playerPed = PlayerPedId()

    if IsPedSittingInAnyVehicle(playerPed) then
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        TaskLeaveVehicle(playerPed, vehicle, 0)
    end
end)