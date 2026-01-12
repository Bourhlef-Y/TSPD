ESX = exports["es_extended"]:getSharedObject()
PlayerData = {}

-- Événement reçu du serveur pour mettre à jour le HUD
RegisterNetEvent('hud:updatePlayerInfo')
AddEventHandler('hud:updatePlayerInfo', function(playerId, playerName, job, grade, gradeNum, gradeImage)
    if gradeImage then
        print(string.format("^2[HUD Client]^7 Image de grade reçue: %s (Grade: %s - %d)", gradeImage, grade, gradeNum))
    else
        print(string.format("^3[HUD Client]^7 Aucune image de grade pour le grade %d (Grade: %s)", gradeNum, grade))
    end
    SendNUIMessage({
        type = "updateAll",
        playerId = playerId,
        playerName = playerName,
        job = job or "Sans emploi",
        grade = grade or "",
        gradeNum = gradeNum or 0,
        gradeImage = gradeImage or nil,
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
            
            -- Récupérer l'image du grade si configurée
            if Config.Jobs[job.name] and Config.Jobs[job.name].gradeImages then
                gradeImage = Config.Jobs[job.name].gradeImages[gradeNum]
                if gradeImage then
                    print(string.format("^2[HUD Client]^7 Image de grade trouvée: %s (Grade: %s - %d)", gradeImage, grade, gradeNum))
                else
                    print(string.format("^3[HUD Client]^7 Aucune image de grade configurée pour le grade %d", gradeNum))
                end
            end
        end
        
        -- Envoyer les informations au HUD
        SendNUIMessage({
            type = "updateAll",
            playerId = playerId,
            playerName = playerName,
            job = jobLabel,
            grade = grade,
            gradeNum = gradeNum,
            gradeImage = gradeImage or nil,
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

-- Mode Debug : Affiche les markers pour tous les points configurés
Citizen.CreateThread(function()
    while true do
        if Config.Debug then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            
            for jobName, data in pairs(Config.Jobs) do
                -- Marker Accueil (Bleu)
                DrawMarker(1, data.accueil.x, data.accueil.y, data.accueil.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0, 100, 255, 200, false, true, 2, false, nil, nil, false)
                DrawMarker(21, data.accueil.x, data.accueil.y, data.accueil.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 100, 255, 200, false, true, 2, false, nil, nil, false)
                if #(playerCoords - data.accueil) < 20.0 then
                    DrawText3D(data.accueil.x, data.accueil.y, data.accueil.z + 2.0, "~b~ACCUEIL~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                end
                
                -- Marker Vestiaire (Vert)
                DrawMarker(1, data.vestiaire.x, data.vestiaire.y, data.vestiaire.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0, 255, 0, 200, false, true, 2, false, nil, nil, false)
                DrawMarker(21, data.vestiaire.x, data.vestiaire.y, data.vestiaire.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 255, 0, 200, false, true, 2, false, nil, nil, false)
                if #(playerCoords - data.vestiaire) < 20.0 then
                    DrawText3D(data.vestiaire.x, data.vestiaire.y, data.vestiaire.z + 2.0, "~g~VESTIAIRE~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                end
                
                -- Marker Armurerie (Orange)
                DrawMarker(1, data.armurerie.x, data.armurerie.y, data.armurerie.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 165, 0, 200, false, true, 2, false, nil, nil, false)
                DrawMarker(21, data.armurerie.x, data.armurerie.y, data.armurerie.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 165, 0, 200, false, true, 2, false, nil, nil, false)
                if #(playerCoords - data.armurerie) < 20.0 then
                    DrawText3D(data.armurerie.x, data.armurerie.y, data.armurerie.z + 2.0, "~o~ARMURERIE~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                end
                
                -- Marker Garage (Jaune)
                if data.garage and data.garage.spawn then
                    DrawMarker(1, data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 0, 200, false, true, 2, false, nil, nil, false)
                    DrawMarker(36, data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z, 0.0, 0.0, data.garage.spawn.w or 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 0, 200, false, true, 2, false, nil, nil, false)
                    if #(playerCoords - vector3(data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z)) < 20.0 then
                        DrawText3D(data.garage.spawn.x, data.garage.spawn.y, data.garage.spawn.z + 2.0, "~y~GARAGE~s~\n" .. data.label .. "\n~y~" .. jobName .. "~s~")
                    end
                end
            end
        end
        Citizen.Wait(0)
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
                        if (PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff() then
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
                        local hasJob = (PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff()
                        OpenMenu('accueil', {job = jobName, label = data.label, color = data.color, hasJob = hasJob})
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
                            OpenMenu('armurerie', {label = data.label, color = data.color, packs = packsTable})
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
                        local hasJob = (PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff()
                        OpenMenu('accueil', {job = jobName, label = data.label, color = data.color, hasJob = hasJob})
                    end,
                    canInteract = function()
                        return not isMenuOpen and ((PlayerData.job and PlayerData.job.name == jobName) or IsPlayerStaff())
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
    end
    
    print("^2[TSPD]^7 Zones ox_target créées")
end

function OpenMenu(type, data)
    isMenuOpen = true -- On bloque le texte
    print("^2[DEBUG]^7 Ouverture du menu : " .. type)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openMenu", type = type, data = data })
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
    
    ESX.ShowNotification("~y~Vous êtes maintenant en civil")
    
    cb('ok')
end)

RegisterNUICallback('closeMenu', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    cb('ok')
end)