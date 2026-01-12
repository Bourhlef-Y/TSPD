-- Système de menottage
local isHandcuffed = false

-- Thread de gestion des menottes (créé une seule fois)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if isHandcuffed then
            local playerPed = PlayerPedId()
            
            -- Désactiver certaines actions
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 25, true) -- Aim
            DisableControlAction(0, 142, true) -- MeleeAttackAlternate
            DisableControlAction(0, 106, true) -- VehicleMouseControlOverride
            
            -- Empêcher le joueur de courir
            if IsPedRagdoll(playerPed) == false then
                DisableControlAction(0, 21, true) -- Sprint
                DisableControlAction(0, 22, true) -- Jump
            end
            
            -- Maintenir l'animation si nécessaire
            if not IsEntityPlayingAnim(playerPed, "mp_arresting", "idle", 3) then
                RequestAnimDict("mp_arresting")
                if HasAnimDictLoaded("mp_arresting") then
                    TaskPlayAnim(playerPed, "mp_arresting", "idle", 8.0, -8, -1, 49, 0, 0, 0, 0)
                end
            end
        else
            Citizen.Wait(500) -- Si pas menotté, attendre plus longtemps
        end
    end
end)

-- Event reçu pour être menotté/démenotté
RegisterNetEvent('myJobSystem:handcuffPlayer')
AddEventHandler('myJobSystem:handcuffPlayer', function(copId)
    local playerPed = PlayerPedId()
    
    if not isHandcuffed then
        -- Activer les menottes
        isHandcuffed = true
        
        -- Animation de menottage
        local playerCoords = GetEntityCoords(playerPed)
        local copPed = GetPlayerPed(GetPlayerFromServerId(copId))
        
        -- Animation pour la cible (personne menottée)
        RequestAnimDict("mp_arrest_paired")
        while not HasAnimDictLoaded("mp_arrest_paired") do
            Citizen.Wait(10)
        end
        
        -- Si le policier est proche, faire une animation synchronisée
        if copPed and copPed ~= 0 and #(playerCoords - GetEntityCoords(copPed)) < 3.0 then
            -- Animation synchronisée
            TaskPlayAnim(playerPed, "mp_arrest_paired", "crook_p2_back_right", 8.0, -8, -1, 48, 0, 0, 0, 0)
            Wait(2000) -- Attendre que l'animation soit terminée
        end
        
        -- Passer à l'animation idle
        RequestAnimDict("mp_arresting")
        while not HasAnimDictLoaded("mp_arresting") do
            Citizen.Wait(10)
        end
        TaskPlayAnim(playerPed, "mp_arresting", "idle", 8.0, -8, -1, 49, 0, 0, 0, 0)
        
        -- Activer les menottes nativement
        SetEnableHandcuffs(playerPed, true)
        
        -- Notification
        ESX.ShowNotification("~r~Vous avez été menotté")
    else
        -- Démenotter
        isHandcuffed = false
        SetEnableHandcuffs(playerPed, false)
        ClearPedTasks(playerPed)
        
        ESX.ShowNotification("~g~Vous avez été démenotté")
    end
end)

-- Event pour l'animation du policier lors du menottage
RegisterNetEvent('myJobSystem:handcuffAnim')
AddEventHandler('myJobSystem:handcuffAnim', function()
    local playerPed = PlayerPedId()
    
    -- Animation pour le policier
    RequestAnimDict("mp_arrest_paired")
    while not HasAnimDictLoaded("mp_arrest_paired") do
        Citizen.Wait(10)
    end
    
    TaskPlayAnim(playerPed, "mp_arrest_paired", "cop_p2_back_right", 8.0, -8, -1, 48, 0, 0, 0, 0)
    Wait(2000)
    ClearPedTasks(playerPed)
end)

-- Event pour démenotter (peut être appelé par d'autres scripts)
RegisterNetEvent('myJobSystem:unhandcuffPlayer')
AddEventHandler('myJobSystem:unhandcuffPlayer', function()
    local playerPed = PlayerPedId()
    
    if isHandcuffed then
        isHandcuffed = false
        SetEnableHandcuffs(playerPed, false)
        ClearPedTasks(playerPed)
        
        ESX.ShowNotification("~g~Vous avez été démenotté")
    end
end)

-- Fonction pour vérifier si le joueur est menotté (export pour d'autres scripts)
function IsPlayerHandcuffed()
    return isHandcuffed
end

-- Export de la fonction
exports('IsHandcuffed', IsPlayerHandcuffed)
