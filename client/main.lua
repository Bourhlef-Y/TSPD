ESX = exports["es_extended"]:getSharedObject()
PlayerData = {}

-- Événement reçu du serveur pour mettre à jour le HUD
RegisterNetEvent('hud:updatePlayerInfo')
AddEventHandler('hud:updatePlayerInfo', function(playerId, playerName, job, grade, gradeNum, gradeImage)
    if gradeImage then
        print(string.format("^2[HUD Client]^7 Image de grade reçue: %s (Grade: %s - %d)", gradeImage, grade, gradeNum))
    else
        print(string.format("^3[HUD Client]^7 Aucune image de grade pour le grade %d (Grade: %s) - Réinitialisation", gradeNum, grade))
    end
    -- Toujours envoyer gradeImage (même si nil) pour que le HUD puisse réinitialiser l'image
    SendNUIMessage({
        type = "updateAll",
        playerId = playerId,
        playerName = playerName,
        job = job or "Sans emploi",
        grade = grade or "",
        gradeNum = gradeNum or 0,
        gradeImage = gradeImage, -- Envoyer nil explicitement si pas d'image (sera converti en null par JSON)
        show = true
    })
end)

-- Fonction pour demander les informations au serveur
local function RequestHUDUpdate()
    TriggerServerEvent('hud:getPlayerInfo')
end

-- Détection de ox_target
local function IsOxTargetAvailable()
    return GetResourceState('ox_target') == 'started'
end

-- Chargement initial du joueur
Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do 
        Citizen.Wait(100) 
    end
    PlayerData = ESX.GetPlayerData()
    print("^2[TSPD]^7 Script chargé. Votre job actuel : " .. PlayerData.job.name)
    
    -- Debug : Affiche tous les points configurés dans la console F8 au démarrage
    for k, v in pairs(Config.Jobs) do
        print("^3[CONFIG]^7 Point Accueil chargé pour " .. k .. " à " .. tostring(v.accueil))
    end
    
    -- Initialiser ox_target si activé dans la config et disponible
    if Config.UseOxTarget then
        Wait(1000) -- Attendre que ox_target soit complètement chargé
        if IsOxTargetAvailable() then
            SetupOxTargetZones()
        else
            print("^3[TSPD]^7 ox_target demandé mais non disponible")
        end
    end
    
    -- Demander la mise à jour du HUD au serveur après le chargement
    Wait(2000)
    RequestHUDUpdate()
end)


-- Événement déclenché lorsque le joueur spawn
AddEventHandler('playerSpawned', function()
    print("[HUD Client] Player spawned - récupération des infos")
    Wait(1000)
    RequestHUDUpdate()
end)

-- Événement pour mettre à jour le groupe (staff)
RegisterNetEvent('esx:setGroup')
AddEventHandler('esx:setGroup', function(group)
    PlayerData.group = group
    print("^2[TSPD]^7 Groupe mis à jour : " .. tostring(group))
end)

-- Mettre à jour PlayerData quand ESX le charge
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = ESX.GetPlayerData()
    print("[HUD Client] ESX Player loaded - récupération des infos")
    Wait(1000)
    RequestHUDUpdate()
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job) 
    PlayerData.job = job 
    PlayerData = ESX.GetPlayerData() -- Mettre à jour toutes les données
    print("^2[TSPD]^7 Nouveau job reçu : " .. job.name)
    
    -- Mettre à jour le HUD directement avec les données du client
    Citizen.SetTimeout(500, function()
        local playerId = GetPlayerServerId(PlayerId())
        local playerName = GetPlayerName(PlayerId())
        local jobLabel = "Sans emploi"
        local grade = ""
        local gradeNum = 0
        local gradeImage = nil
        
        if job then
            -- Récupérer le label du job
            if Config.Jobs[job.name] then
                jobLabel = Config.Jobs[job.name].label
            else
                jobLabel = job.label or job.name or "Sans emploi"
            end

            -- Récupérer le numéro de grade
            if type(job.grade) == "number" then
                gradeNum = job.grade
            elseif type(job.grade) == "table" and job.grade.grade then
                gradeNum = job.grade.grade
            end
            
            -- Récupérer le grade (plusieurs méthodes selon la version d'ESX)
            if job.grade_label then
                grade = job.grade_label
            elseif job.grade then
                if type(job.grade) == "table" then
                    grade = job.grade.label or job.grade.name or ""
                else
                    -- Si c'est juste un nombre, essayer de récupérer via ESX
                    local jobData = ESX.GetJob(job.name)
                    if jobData and jobData.grades then
                        local gradeData = jobData.grades[tostring(job.grade)]
                        if gradeData then
                            grade = gradeData.label or gradeData.name or ""
                        end
                    end
                end
            end
            
            -- Récupérer l'image du grade si configurée (toujours vérifier pour réinitialiser si pas d'image)
            if Config.Jobs[job.name] and Config.Jobs[job.name].gradeImages then
                gradeImage = Config.Jobs[job.name].gradeImages[gradeNum]
                if gradeImage then
                    print(string.format("^2[HUD Client]^7 Image de grade trouvée: %s (Grade: %s - %d)", gradeImage, grade, gradeNum))
                else
                    print(string.format("^3[HUD Client]^7 Aucune image de grade configurée pour %s grade %d", job.name, gradeNum))
                    gradeImage = nil -- S'assurer que c'est nil et pas undefined
                end
            else
                -- Si le job n'a pas de gradeImages configuré, s'assurer que gradeImage est nil
                gradeImage = nil
                print(string.format("^3[HUD Client]^7 Job %s n'a pas de gradeImages configuré", job.name))
            end
        else
            -- Si pas de job, s'assurer que gradeImage est nil
            gradeImage = nil
        end
        
        -- Toujours envoyer gradeImage (même si nil) pour réinitialiser l'image dans le HUD
        -- Important: envoyer gradeImage explicitement même si nil pour forcer la réinitialisation
        SendNUIMessage({
            type = "updateAll",
            playerId = playerId,
            playerName = playerName,
            job = jobLabel,
            grade = grade,
            gradeNum = gradeNum,
            gradeImage = gradeImage, -- Envoyer nil explicitement si pas d'image (sera converti en null par JSON)
            show = true
        })
    end)
end)

-- Événements pour afficher/masquer le HUD
RegisterNetEvent('hud:show')
AddEventHandler('hud:show', function()
    SendNUIMessage({ type = "show" })
end)

RegisterNetEvent('hud:hide')
AddEventHandler('hud:hide', function()
    SendNUIMessage({ type = "hide" })
end)

isMenuOpen = false -- Variable globale pour savoir si un menu est ouvert

-- Mode Debug : Affiche les markers pour tous les points configurés (OPTIMISÉ)
Citizen.CreateThread(function()
    while true do
        local sleep = 500 -- Par défaut, vérifier toutes les 500ms

        if Config.Debug then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local isNearAnyPoint = false

            for jobName, data in pairs(Config.Jobs) do
                -- Vérifier d'abord si le joueur est proche (distance de 100m) avant de dessiner
                local distAccueil = #(playerCoords - data.accueil)
                local distVestiaire = #(playerCoords - data.vestiaire)
                local distArmurerie = #(playerCoords - data.armurerie)

                if distAccueil < 100.0 or distVestiaire < 100.0 or distArmurerie < 100.0 then
                    isNearAnyPoint = true

                    -- Marker Accueil (Bleu) - seulement si proche
                    if distAccueil < 50.0 then
                        DrawMarker(1, data.accueil.x, data.accueil.y, data.accueil.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0, 100, 255, 200, false, true, 2, false, nil, nil, false)
                        DrawMarker(21, data.accueil.x, data.accueil.y, data.accueil.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 100, 255, 200, false, true, 2, false, nil, nil, false)
                        if distAccueil < 20.0 then
                            DrawText3D(data.accueil.x, data.accueil.y, data.accueil.z + 2.0, "~b~ACCUEIL~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                        end
                    end

                    -- Marker Vestiaire (Vert) - seulement si proche
                    if distVestiaire < 50.0 then
                        DrawMarker(1, data.vestiaire.x, data.vestiaire.y, data.vestiaire.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0, 255, 0, 200, false, true, 2, false, nil, nil, false)
                        DrawMarker(21, data.vestiaire.x, data.vestiaire.y, data.vestiaire.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 255, 0, 200, false, true, 2, false, nil, nil, false)
                        if distVestiaire < 20.0 then
                            DrawText3D(data.vestiaire.x, data.vestiaire.y, data.vestiaire.z + 2.0, "~g~VESTIAIRE~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                        end
                    end

                    -- Marker Armurerie (Orange) - seulement si proche
                    if distArmurerie < 50.0 then
                        DrawMarker(1, data.armurerie.x, data.armurerie.y, data.armurerie.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 165, 0, 200, false, true, 2, false, nil, nil, false)
                        DrawMarker(21, data.armurerie.x, data.armurerie.y, data.armurerie.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 165, 0, 200, false, true, 2, false, nil, nil, false)
                        if distArmurerie < 20.0 then
                            DrawText3D(data.armurerie.x, data.armurerie.y, data.armurerie.z + 2.0, "~o~ARMURERIE~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                        end
                    end

                    -- Marker Garage (Jaune) - seulement si proche
                    if data.garage and data.garage.spawn then
                        local garageCoords = vector3(data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z)
                        local distGarage = #(playerCoords - garageCoords)
                        if distGarage < 50.0 then
                            DrawMarker(1, data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 0, 200, false, true, 2, false, nil, nil, false)
                            DrawMarker(36, data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z, 0.0, 0.0, data.garage.spawn.w or 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 0, 200, false, true, 2, false, nil, nil, false)
                            if distGarage < 20.0 then
                                DrawText3D(data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z + 2.0, "~y~GARAGE~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                            end
                        end
                    end
                end
            end

            -- Si proche d'un point, dessiner plus souvent pour une animation fluide
            if isNearAnyPoint then
                sleep = 0
            end
        end

        Citizen.Wait(sleep)
    end
end)

-- Fonction pour dessiner du texte 3D (utilisée en mode debug)
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local camCoords = GetGameplayCamCoord()
    local distance = #(vector3(camCoords.x, camCoords.y, camCoords.z) - vector3(x, y, z))
    
    local scale = (1 / distance) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    scale = scale * fov
    
    if onScreen then
        SetTextScale(0.0 * scale, 0.35 * scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

local isFloatingTextVisible = false

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        local found = false

        -- Si le menu est ouvert, on ne check rien et on n'affiche rien
        if not isMenuOpen then 
            for jobName, data in pairs(Config.Jobs) do
                
                -- ACCUEIL (accessible à tous) - Utilise ox_target si activé
                if not (Config.UseOxTarget and IsOxTargetAvailable()) and #(coords - data.accueil) < Config.DrawDistance then
                    sleep = 0
                    local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(data.accueil.x, data.accueil.y, data.accueil.z + 1.0)
                    
                    if onScreen then
                        local text = ""
                        local currentJob = PlayerData.job and PlayerData.job.name or nil
                        if currentJob and currentJob == jobName and currentJob ~= 'unemployed' then
                            text = "Options"
                        else
                            text = "Rejoindre"
                        end
                        
                        SendNUIMessage({
                            action = "updateFloatingText",
                            x = screenX,
                            y = screenY,
                            text = text
                        })
                        isFloatingTextVisible = true
                        found = true
                    end
                    
                    if IsControlJustReleased(0, 38) then
                        -- hasJob = true si le joueur a déjà ce job spécifique (pas unemployed, pas autre job)
                        local currentJob = PlayerData.job and PlayerData.job.name or nil
                        local hasJob = (currentJob and currentJob == jobName and currentJob ~= 'unemployed') or false
                        local whitelisted = data.whitelisted or false
                        OpenMenu('accueil', {job = jobName, label = data.label, color = data.color, hasJob = hasJob, whitelisted = whitelisted})
                    end
                end

                -- POINTS D'INTERACTION (uniquement si le joueur a le job requis OU est staff)
                if (PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff() then
                    -- Vestiaire - Utilise ox_target si activé
                    if not (Config.UseOxTarget and IsOxTargetAvailable()) and #(coords - data.vestiaire) < Config.DrawDistance then
                        sleep = 0
                        local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(data.vestiaire.x, data.vestiaire.y, data.vestiaire.z + 1.0)
                        
                        if onScreen then
                            SendNUIMessage({
                                action = "updateFloatingText",
                                x = screenX,
                                y = screenY,
                                text = "Vestiaires"
                            })
                            isFloatingTextVisible = true
                            found = true
                        end

                        if IsControlJustReleased(0, 38) then
                            -- Préparer la liste des tenues disponibles
                            local playerGrade = (PlayerData.job and PlayerData.job.grade) or 0
                            local uniformsList = {}
                            local uniformsTable = {}
                            local isStaff = IsPlayerStaff()
                            
                            if Config.Jobs[jobName] and Config.Jobs[jobName].uniforms then
                                local availableUniformsMap = {}
                                
                                if isStaff then
                                    -- Staff : accès à TOUTES les tenues de tous les grades
                                    for gradeLevel, uniformsAtGrade in pairs(Config.Jobs[jobName].uniforms) do
                                        for uniformName, _ in pairs(uniformsAtGrade) do
                                            availableUniformsMap[uniformName] = true
                                        end
                                    end
                                else
                                    -- Non-staff : seulement les tenues selon le grade
                                    local gradeNum = tonumber(playerGrade) or 0
                                    for i = 0, gradeNum do
                                        if Config.Jobs[jobName].uniforms[i] then
                                            for uniformName, _ in pairs(Config.Jobs[jobName].uniforms[i]) do
                                                availableUniformsMap[uniformName] = true
                                            end
                                        end
                                    end
                                end

                                for name, _ in pairs(availableUniformsMap) do
                                    table.insert(uniformsTable, { name = name })
                                end
                                
                                table.sort(uniformsTable, function(a, b) return a.name < b.name end)
                                uniformsList = uniformsTable
                            end
                            
                            OpenMenu('vestiaire', {
                                label = data.label, 
                                color = data.color, 
                                uniforms = uniformsList,
                                jobName = jobName
                            })
                        end
                    end
                    
                    -- Armurerie - Utilise ox_target si activé
                    if not (Config.UseOxTarget and IsOxTargetAvailable()) and data.armurerie and #(coords - data.armurerie) < Config.DrawDistance then
                        sleep = 0
                        local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(data.armurerie.x, data.armurerie.y, data.armurerie.z + 1.0)
                        
                        if onScreen then
                            SendNUIMessage({
                                action = "updateFloatingText",
                                x = screenX,
                                y = screenY,
                                text = "Armurerie"
                            })
                            isFloatingTextVisible = true
                            found = true
                        end

                        if IsControlJustReleased(0, 38) then
                            local packsTable = {}
                            local isStaff = IsPlayerStaff()
                            
                            if Config.Jobs[jobName] and Config.Jobs[jobName].weaponPacks then
                                if isStaff then
                                    -- Staff : accès à TOUS les packs d'armes de tous les grades
                                    for gradeLevel, packsAtGrade in pairs(Config.Jobs[jobName].weaponPacks) do
                                        for packName, packContent in pairs(packsAtGrade) do
                                            packsTable[packName] = packContent
                                        end
                                    end
                                else
                                    -- Non-staff : seulement les packs selon le grade
                                    local playerGrade = tonumber((PlayerData.job and PlayerData.job.grade) or 0) or 0
                                    for i = 0, playerGrade do
                                        if Config.Jobs[jobName].weaponPacks[i] then
                                            for packName, packContent in pairs(Config.Jobs[jobName].weaponPacks[i]) do
                                                packsTable[packName] = packContent
                                            end
                                        end
                                    end
                                end
                            end
                            OpenMenu('armurerie', {label = data.label, color = data.color, packs = packsTable, jobName = jobName})
                        end
                    end
                    
                    -- Garage (Sortir véhicule) - Utilise ox_target si activé
                    if not (Config.UseOxTarget and IsOxTargetAvailable()) and data.garage and data.garage.spawn and #(coords - vector3(data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z)) < Config.DrawDistance then
                        sleep = 0
                        local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z + 1.0)
                        
                        if onScreen then
                            SendNUIMessage({
                                action = "updateFloatingText",
                                x = screenX,
                                y = screenY,
                                text = "Garage"
                            })
                            isFloatingTextVisible = true
                            found = true
                        end

                        if IsControlJustReleased(0, 38) then
                            OpenMenu('garage', {label = data.label, color = data.color, vehicles = data.vehicles})
                        end
                    end

                    -- Garage (Ranger véhicule)
                    if data.garage and data.garage.deletePoint and IsPedInAnyVehicle(playerPed, false) then
                        -- Marker visuel pour le point de rangement
                        if #(coords - data.garage.deletePoint) < 50.0 then
                            sleep = 0
                            DrawMarker(1, data.garage.deletePoint.x, data.garage.deletePoint.y, data.garage.deletePoint.z - 1.0, 
                                0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                                3.0, 3.0, 1.0, 
                                255, 0, 0, 100, 
                                false, true, 2, false, nil, nil, false
                            )
                        end

                        if #(coords - data.garage.deletePoint) < Config.DrawDistance then
                            sleep = 0
                            local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(data.garage.deletePoint.x, data.garage.deletePoint.y, data.garage.deletePoint.z + 1.0)
                            
                            if onScreen then
                                SendNUIMessage({
                                    action = "updateFloatingText",
                                    x = screenX,
                                    y = screenY,
                                    text = "Ranger"
                                })
                                isFloatingTextVisible = true
                                found = true
                            end

                            if IsControlJustReleased(0, 38) then
                                local vehicle = GetVehiclePedIsIn(playerPed, false)
                                ESX.Game.DeleteVehicle(vehicle)
                                ESX.ShowNotification("~g~Véhicule rangé")
                            end
                        end
                    end
                end
                
                -- POINT GESTION RH (système par défaut si ox_target désactivé)
                if not (Config.UseOxTarget and IsOxTargetAvailable()) and data.bossPoint and CanManageEmployees(jobName) then
                    if #(coords - data.bossPoint) < Config.DrawDistance then
                        sleep = 0
                        local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(data.bossPoint.x, data.bossPoint.y, data.bossPoint.z + 1.0)
                        
                        if onScreen then
                            SendNUIMessage({
                                action = "updateFloatingText",
                                x = screenX,
                                y = screenY,
                                text = "Gestion Entreprise"
                            })
                            isFloatingTextVisible = true
                            found = true
                        end
                        
                        if IsControlJustReleased(0, 38) then
                            TriggerServerEvent('myJobSystem:getEmployees', jobName)
                        end
                    end
                end
            end
        end

        -- Si aucun point n'est actif mais qu'on affichait quelque chose, on cache
        if not found and isFloatingTextVisible then
            SendNUIMessage({ action = "hideFloatingText" })
            isFloatingTextVisible = false
        end

        Citizen.Wait(sleep)
    end
end)

-- Fonction pour initialiser les zones ox_target
function SetupOxTargetZones()
    if not IsOxTargetAvailable() then return end
    
    for jobName, data in pairs(Config.Jobs) do
        -- Zone Accueil (accessible à tous)
        exports.ox_target:addSphereZone({
            coords = data.accueil,
            radius = Config.DrawDistance,
            debug = Config.Debug,
            options = {
                {
                    name = 'accueil_' .. jobName,
                    label = 'Accueil',
                    icon = 'fa-solid fa-building',
                    onSelect = function()
                        -- hasJob = true si le joueur a déjà ce job spécifique (pas unemployed, pas autre job)
                        local currentJob = PlayerData.job and PlayerData.job.name or nil
                        local hasJob = (currentJob and currentJob == jobName and currentJob ~= 'unemployed') or false
                        local whitelisted = data.whitelisted or false
                        OpenMenu('accueil', {job = jobName, label = data.label, color = data.color, hasJob = hasJob, whitelisted = whitelisted})
                    end,
                    canInteract = function()
                        -- L'accueil est accessible à tous (civil, membre du job, staff)
                        return not isMenuOpen
                    end
                }
            }
        })
        
        -- Zone Vestiaire (pour les membres du job ou les staffs)
        exports.ox_target:addSphereZone({
            coords = data.vestiaire,
            radius = Config.DrawDistance,
            debug = Config.Debug,
            options = {
                {
                    name = 'vestiaire_' .. jobName,
                    label = 'Vestiaires',
                    icon = 'fa-solid fa-tshirt',
                    -- Pas de groups pour permettre l'accès aux staffs sans le job (ou staff)
                    onSelect = function()
                        local playerGrade = (PlayerData.job and PlayerData.job.grade) or 0
                        local uniformsList = {}
                        local uniformsTable = {}
                        local isStaff = IsPlayerStaff()
                        
                        if Config.Jobs[jobName] and Config.Jobs[jobName].uniforms then
                            local availableUniformsMap = {}
                            
                            if isStaff then
                                -- Staff : accès à TOUTES les tenues de tous les grades
                                for gradeLevel, uniformsAtGrade in pairs(Config.Jobs[jobName].uniforms) do
                                    for uniformName, _ in pairs(uniformsAtGrade) do
                                        availableUniformsMap[uniformName] = true
                                    end
                                end
                            else
                                -- Non-staff : seulement les tenues selon le grade
                                local gradeNum = tonumber(playerGrade) or 0
                                for i = 0, gradeNum do
                                    if Config.Jobs[jobName].uniforms[i] then
                                        for uniformName, _ in pairs(Config.Jobs[jobName].uniforms[i]) do
                                            availableUniformsMap[uniformName] = true
                                        end
                                    end
                                end
                            end

                            for name, _ in pairs(availableUniformsMap) do
                                table.insert(uniformsTable, { name = name })
                            end
                            
                            table.sort(uniformsTable, function(a, b) return a.name < b.name end)
                            uniformsList = uniformsTable
                        end
                        
                        OpenMenu('vestiaire', {
                            label = data.label, 
                            color = data.color, 
                            uniforms = uniformsList,
                            jobName = jobName
                        })
                    end,
                    canInteract = function()
                        return not isMenuOpen and ((PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff())
                    end
                }
            }
        })
        
        -- Zone Armurerie (pour les membres du job ou les staffs)
        exports.ox_target:addSphereZone({
            coords = data.armurerie,
            radius = Config.DrawDistance,
            debug = Config.Debug,
            options = {
                {
                    name = 'armurerie_' .. jobName,
                    label = 'Armurerie',
                    icon = 'fa-solid fa-shield-halved',
                    -- Pas de groups pour permettre l'accès aux staffs sans le job
                    onSelect = function()
                        local packsTable = {}
                        local isStaff = IsPlayerStaff()
                        
                        if Config.Jobs[jobName] and Config.Jobs[jobName].weaponPacks then
                            if isStaff then
                                -- Staff : accès à TOUS les packs d'armes de tous les grades
                                for gradeLevel, packsAtGrade in pairs(Config.Jobs[jobName].weaponPacks) do
                                    for packName, packContent in pairs(packsAtGrade) do
                                        packsTable[packName] = packContent
                                    end
                                end
                            else
                                -- Non-staff : seulement les packs selon le grade
                                local playerGrade = tonumber((PlayerData.job and PlayerData.job.grade) or 0) or 0
                                for i = 0, playerGrade do
                                    if Config.Jobs[jobName].weaponPacks[i] then
                                        for packName, packContent in pairs(Config.Jobs[jobName].weaponPacks[i]) do
                                            packsTable[packName] = packContent
                                        end
                                    end
                                end
                            end
                        end
                        OpenMenu('armurerie', {label = data.label, color = data.color, packs = packsTable, jobName = jobName})
                    end,
                    canInteract = function()
                        return not isMenuOpen and ((PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff())
                    end
                }
            }
        })
        
        -- Zone Garage - Sortir véhicule (pour les membres du job ou les staffs)
        if data.garage and data.garage.spawn then
            exports.ox_target:addSphereZone({
                coords = vector3(data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z),
                radius = Config.DrawDistance,
                debug = Config.Debug,
                options = {
                    {
                        name = 'garage_spawn_' .. jobName,
                        label = 'Garage',
                        icon = 'fa-solid fa-car',
                        -- Pas de groups pour permettre l'accès aux staffs sans le job
                        onSelect = function()
                            OpenMenu('garage', {label = data.label, color = data.color, vehicles = data.vehicles})
                        end,
                        canInteract = function()
                            return not isMenuOpen and ((PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff())
                        end
                    }
                }
            })
        end
        
        -- Zone Garage - Ranger véhicule (N'utilise PAS ox_target, utilise le système par défaut)
        -- Le point de suppression utilise toujours le système par défaut (distance + E)
        
        -- Zone Gestion RH (pour les grades >= bossGrade)
        if data.bossPoint then
            exports.ox_target:addSphereZone({
                coords = data.bossPoint,
                radius = Config.DrawDistance,
                debug = Config.Debug,
                options = {
                    {
                        name = 'boss_' .. jobName,
                        label = 'Gestion Entreprise',
                        icon = 'fa-solid fa-building',
                        onSelect = function()
                            -- Demander la liste des employés au serveur
                            TriggerServerEvent('myJobSystem:getEmployees', jobName)
                        end,
                        canInteract = function()
                            return not isMenuOpen and CanManageEmployees(jobName)
                        end
                    }
                }
            })
        end
    end
    
    print("^2[TSPD]^7 Zones ox_target créées")
end

function OpenMenu(type, data)
    isMenuOpen = true -- On bloque le texte
    print("^2[DEBUG]^7 Ouverture du menu : " .. type)
    
    -- Si c'est le menu armurerie, stocker les packs pour le fallback
    if type == 'armurerie' and data.packs then
        TriggerEvent('myJobSystem:storeArmureriePacks', data.packs)
    end
    
    -- Si c'est le menu admin, s'assurer que le focus NUI est bien activé
    if type == 'admin' then
        print("^2[ADMIN MENU CLIENT]^7 Ouverture du menu admin, activation du focus NUI")
        print("^2[ADMIN MENU CLIENT]^7 Données envoyées au NUI:", json.encode(data))
    end
    
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openMenu", type = type, data = data })
    
    -- Vérifier que le focus est bien activé après un court délai (pour le menu admin)
    if type == 'admin' then
        Citizen.SetTimeout(100, function()
            if isMenuOpen then
                print("^2[ADMIN MENU CLIENT]^7 Vérification: isMenuOpen=" .. tostring(isMenuOpen))
            else
                print("^1[ADMIN MENU CLIENT]^7 ERREUR: isMenuOpen est false après l'ouverture!")
            end
        end)
        
        -- Vérifier périodiquement que le menu est toujours ouvert (pour debug)
        Citizen.CreateThread(function()
            local checkCount = 0
            while isMenuOpen and type == 'admin' do
                Citizen.Wait(1000)
                checkCount = checkCount + 1
                if checkCount <= 5 then -- Log seulement les 5 premières secondes
                    print("^2[ADMIN MENU CLIENT]^7 Menu admin toujours ouvert (check #" .. checkCount .. ")")
                end
            end
        end)
    end
end

-- CALLBACKS NUI
RegisterNUICallback('confirmJob', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    TriggerServerEvent('myJobSystem:setJob', data.job)
    cb('ok')
end)

RegisterNUICallback('confirmCivil', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    
    -- Retirer les armes
    RemoveAllPedWeapons(PlayerPedId(), true)
    
    -- Remettre la tenue de base sauvegardée
    ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
        TriggerEvent('skinchanger:loadSkin', skin)
    end)
    
    -- Changer le job côté serveur
    TriggerServerEvent('myJobSystem:setCivil')
    
    -- Attendre que ESX mette à jour le job avant de mettre à jour PlayerData
    Citizen.SetTimeout(500, function()
        PlayerData = ESX.GetPlayerData()
        print("^2[TSPD]^7 PlayerData mis à jour après retour en civil. Job: " .. (PlayerData.job and PlayerData.job.name or "nil"))
    end)
    
    ESX.ShowNotification("~y~Vous êtes maintenant en civil")
    
    cb('ok')
end)

RegisterNUICallback('closeMenu', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    cb('ok')
end)

-- Callback pour mettre à jour le thème et le mode HUD
RegisterNUICallback('updateTheme', function(data, cb)
    -- Sauvegarder les préférences (optionnel - peut être stocké dans la base de données)
    if data.theme then
        -- Envoyer au HUD
        SendNUIMessage({
            type = "updateAll",
            theme = data.theme,
            hudMode = data.hudMode
        })
    end
    cb('ok')
end)

-- Event pour recevoir la liste des employés du serveur
RegisterNetEvent('myJobSystem:receiveEmployees')
AddEventHandler('myJobSystem:receiveEmployees', function(employees, jobName, jobLabel, jobColor)
    -- Si le menu RH est déjà ouvert, on met juste à jour les employés
    -- Sinon on ouvre le menu normalement
    if isMenuOpen then
        -- Forcer la mise à jour en envoyant le message même si le menu est ouvert
        -- Utiliser Citizen.Wait(0) pour s'assurer que NUI reçoit bien le message
        Citizen.CreateThread(function()
            Citizen.Wait(0)
            SendNUIMessage({
                action = "updateEmployees",
                employees = employees,
                jobName = jobName,
                label = jobLabel,
                color = jobColor
            })
        end)
    else
        OpenMenu('rh', {
            employees = employees,
            jobName = jobName,
            label = jobLabel,
            color = jobColor
        })
    end
end)


-- Callbacks NUI pour la gestion RH
RegisterNUICallback('promoteEmployee', function(data, cb)
    local targetIdNum = tonumber(data.targetId)
    if targetIdNum then
        TriggerServerEvent('myJobSystem:promoteEmployee', targetIdNum, data.jobName)
    else
        print("^1[ERREUR TSPD]^7 ID invalide lors de la promotion: " .. tostring(data.targetId))
        ESX.ShowNotification("~r~Erreur: ID invalide")
    end
    -- Le serveur renvoie automatiquement la liste mise à jour après 100ms
    cb('ok')
end)

RegisterNUICallback('demoteEmployee', function(data, cb)
    TriggerServerEvent('myJobSystem:demoteEmployee', data.targetId, data.jobName)
    -- Le serveur renvoie automatiquement la liste mise à jour après 100ms
    cb('ok')
end)

RegisterNUICallback('fireEmployee', function(data, cb)
    TriggerServerEvent('myJobSystem:fireEmployee', data.targetId, data.jobName)
    -- Le serveur renvoie automatiquement la liste mise à jour après 100ms
    cb('ok')
end)

-- Event pour recevoir les statistiques admin
RegisterNetEvent('myJobSystem:receiveAdminStats')
AddEventHandler('myJobSystem:receiveAdminStats', function(stats, jobsList)
    print("^2[ADMIN MENU CLIENT]^7 Statistiques reçues du serveur")
    print("^2[ADMIN MENU CLIENT]^7 Type de stats:", type(stats))
    print("^2[ADMIN MENU CLIENT]^7 Type de jobsList:", type(jobsList))
    
    if stats then
        print("^2[ADMIN MENU CLIENT]^7 Nombre de stats:", #stats)
        local statsCount = 0
        for k, v in pairs(stats) do
            statsCount = statsCount + 1
            print(string.format("^2[ADMIN MENU CLIENT]^7   Stat[%s]: label=%s, online=%d, offline=%d, total=%d", 
                tostring(k), tostring(v.label or "N/A"), tonumber(v.online) or 0, tonumber(v.offline) or 0, tonumber(v.total) or 0))
        end
        print("^2[ADMIN MENU CLIENT]^7 Total de stats (pairs):", statsCount)
    else
        print("^1[ADMIN MENU CLIENT]^7 ERREUR: stats est nil!")
    end
    
    if jobsList then
        local jobsCount = 0
        for k, v in pairs(jobsList) do
            jobsCount = jobsCount + 1
        end
        print("^2[ADMIN MENU CLIENT]^7 Nombre de jobs:", jobsCount)
    else
        print("^1[ADMIN MENU CLIENT]^7 ERREUR: jobsList est nil!")
    end
    
    OpenMenu('admin', {
        stats = stats,
        jobs = jobsList,
        label = "Administration",
        color = "#6366f1"
    })
end)

-- Callback pour demander les stats d'un job spécifique
RegisterNUICallback('adminGetJobStats', function(data, cb)
    -- Pour l'instant, on peut juste fermer et rouvrir avec les stats
    -- Ou implémenter une fonctionnalité plus avancée
    cb('ok')
end)

-- Thread pour gérer la fermeture du menu avec ESC (mais pas pour le menu admin qui doit rester ouvert)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if isMenuOpen then
            -- Désactiver les contrôles du jeu quand le menu est ouvert
            DisableControlAction(0, 1, true) -- LookLeftRight
            DisableControlAction(0, 2, true) -- LookUpDown
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 142, true) -- MeleeAttackAlternate
            DisableControlAction(0, 106, true) -- VehicleMouseControlOverride
            
            -- Gérer la fermeture avec ESC (mais seulement si ce n'est pas le menu admin)
            if IsControlJustReleased(0, 322) then -- ESC key
                -- Vérifier quel menu est ouvert en envoyant un message au NUI
                SendNUIMessage({ action = "checkMenuType" })
                -- Le NUI répondra avec closeMenu si ce n'est pas le menu admin
            end
        else
            Citizen.Wait(500)
        end
    end
end)