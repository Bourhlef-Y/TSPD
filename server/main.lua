ESX = exports["es_extended"]:getSharedObject()

-- ============================================
-- SYSTÈME DE SÉCURITÉ
-- ============================================

-- Rate limiting pour éviter les abus
local RateLimiters = {}
local function IsRateLimited(playerId, action, limitMs)
    limitMs = limitMs or 1000
    if not RateLimiters[playerId] then
        RateLimiters[playerId] = {}
    end
    local now = GetGameTimer()
    local lastCall = RateLimiters[playerId][action] or 0
    if (now - lastCall) < limitMs then
        return true
    end
    RateLimiters[playerId][action] = now
    return false
end

-- Nettoyage des rate limiters quand un joueur se déconnecte
AddEventHandler('playerDropped', function()
    RateLimiters[source] = nil
end)

-- Logging d'audit pour les actions sensibles
local function LogAudit(action, sourceId, targetId, jobName, details)
    local timestamp = os.date("%Y-%m-%d %H:%M:%S")
    local sourceName = sourceId and GetPlayerName(sourceId) or "N/A"
    local targetName = targetId and GetPlayerName(targetId) or "N/A"
    print(string.format("^3[AUDIT]^7 [%s] %s | Source: #%s (%s) | Target: #%s (%s) | Job: %s | %s",
        timestamp, action, tostring(sourceId), sourceName, tostring(targetId), targetName, jobName or "N/A", details or ""))
end

-- Validation des paramètres
local function ValidateJobName(jobName)
    if type(jobName) ~= "string" then return false end
    if not Config.Jobs[jobName] then return false end
    return true
end

local function ValidateTargetId(targetId)
    targetId = tonumber(targetId)
    if not targetId or targetId < 1 then return nil end
    return targetId
end


-- ============================================
-- FONCTIONS HELPER
-- ============================================

-- Fonction helper pour récupérer l'image du grade
local function GetGradeImage(jobName, gradeNum)
    -- Vérifier que le job existe et a des images de grade configurées
    if not Config.Jobs[jobName] or not Config.Jobs[jobName].gradeImages then
        return nil
    end
    
    -- Récupérer l'image spécifique pour ce grade exact
    local image = Config.Jobs[jobName].gradeImages[gradeNum]
    
    -- Retourner nil si aucune image n'est configurée pour ce grade
    -- Cela garantit qu'une image d'un autre grade ne sera pas utilisée
    return image or nil
end

-- Fonction helper pour récupérer les infos de grade d'un joueur (évite code dupliqué)
local function GetPlayerGradeInfo(xPlayer)
    local gradeNum = 0
    local gradeLabel = ""

    if not xPlayer or not xPlayer.job then
        return gradeNum, gradeLabel
    end

    -- Récupération du numéro de grade
    if type(xPlayer.job.grade) == "number" then
        gradeNum = xPlayer.job.grade
    elseif type(xPlayer.job.grade) == "table" and xPlayer.job.grade.grade then
        gradeNum = xPlayer.job.grade.grade
    elseif type(xPlayer.job.grade) == "string" then
        gradeNum = tonumber(xPlayer.job.grade) or 0
    end

    -- Récupération du label du grade
    if xPlayer.job.grade_label then
        gradeLabel = xPlayer.job.grade_label
    elseif xPlayer.job.grade then
        if type(xPlayer.job.grade) == "table" then
            gradeLabel = xPlayer.job.grade.label or xPlayer.job.grade.name or ""
        else
            local jobData = ESX.GetJob(xPlayer.job.name)
            if jobData and jobData.grades then
                local gradeData = jobData.grades[tostring(xPlayer.job.grade)]
                if gradeData then
                    gradeLabel = gradeData.label or gradeData.name or ""
                end
            end
        end
    end

    return gradeNum, gradeLabel
end

-- Fonction helper pour récupérer le nom complet d'un joueur
local function GetPlayerFullName(xPlayer, playerId)
    local playerName = GetPlayerName(playerId)
    local firstName = xPlayer.get('firstName') or (xPlayer.variables and xPlayer.variables.firstName) or nil
    local lastName = xPlayer.get('lastName') or (xPlayer.variables and xPlayer.variables.lastName) or nil
    if firstName and lastName then
        playerName = firstName .. " " .. lastName
    elseif xPlayer.getName then
        playerName = xPlayer.getName() or playerName
    end
    return playerName
end

-- Événement serveur pour envoyer les informations du joueur au HUD
RegisterServerEvent('hud:getPlayerInfo')
AddEventHandler('hud:getPlayerInfo', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        local playerId = _source
        local playerName = GetPlayerName(_source)
        local job = "Sans emploi"
        local grade = ""
        local gradeNum = 0
        
        -- Récupérer le nom/prénom du joueur depuis ESX
        local firstName = xPlayer.get('firstName') or (xPlayer.variables and xPlayer.variables.firstName) or nil
        local lastName = xPlayer.get('lastName') or (xPlayer.variables and xPlayer.variables.lastName) or nil
        
        if firstName and lastName then
            playerName = firstName .. " " .. lastName
        elseif xPlayer.getName then
            playerName = xPlayer.getName() or GetPlayerName(_source)
        end
        
        -- Récupérer le métier et le grade
        local gradeImage = nil
        if xPlayer.job then
            if Config.Jobs[xPlayer.job.name] then
                job = Config.Jobs[xPlayer.job.name].label
            else
                job = xPlayer.job.label or xPlayer.job.name or "Sans emploi"
            end
            
            -- Récupérer le grade (plusieurs méthodes selon la version d'ESX)
            if xPlayer.job then
                -- Récupération du numéro de grade
                if type(xPlayer.job.grade) == "number" then
                    gradeNum = xPlayer.job.grade
                elseif type(xPlayer.job.grade) == "table" and xPlayer.job.grade.grade then
                    gradeNum = xPlayer.job.grade.grade
                elseif type(xPlayer.job.grade) == "string" then
                    gradeNum = tonumber(xPlayer.job.grade) or 0
                end

                -- Essayer d'abord grade_label (méthode la plus courante)
                if xPlayer.job.grade_label then
                    grade = xPlayer.job.grade_label
                elseif xPlayer.job.grade then
                    if type(xPlayer.job.grade) == "table" then
                        grade = xPlayer.job.grade.label or xPlayer.job.grade.name or ""
                    else
                        -- Si c'est juste un nombre, essayer de récupérer le label via ESX
                        local jobData = ESX.GetJob(xPlayer.job.name)
                        if jobData and jobData.grades then
                            local gradeData = jobData.grades[tostring(xPlayer.job.grade)]
                            if gradeData then
                                grade = gradeData.label or gradeData.name or ""
                            end
                        end
                    end
                end
                
                -- Récupérer l'image du grade si configurée (toujours appeler pour réinitialiser si pas d'image)
                gradeImage = GetGradeImage(xPlayer.job.name, gradeNum)
                if gradeImage then
                    print(string.format("^2[HUD]^7 Image de grade trouvée pour %s grade %d: %s", xPlayer.job.name, gradeNum, gradeImage))
                else
                    print(string.format("^3[HUD]^7 Aucune image de grade pour %s grade %d", xPlayer.job.name, gradeNum))
                end
            end
        end
        
        -- Toujours envoyer gradeImage (même si nil) pour réinitialiser l'image dans le HUD
        TriggerClientEvent('hud:updatePlayerInfo', _source, playerId, playerName, job, grade, gradeNum, gradeImage)
    end
end)


-- Événement pour changer le métier d'un joueur
RegisterNetEvent('myJobSystem:setJob')
AddEventHandler('myJobSystem:setJob', function(jobName)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer and Config.Jobs[jobName] then
        -- On définit le job au grade 0
        xPlayer.setJob(jobName, 0)
        
        -- Notification de succès
        TriggerClientEvent('esx:showNotification', _source, "Vous avez rejoint la ~b~" .. Config.Jobs[jobName].label)
        
        -- Mettre à jour le HUD après changement de job
        Citizen.SetTimeout(1000, function()
            -- Recharger les données du joueur pour obtenir le grade mis à jour
            local updatedPlayer = ESX.GetPlayerFromId(_source)
            if not updatedPlayer then return end
            
            local playerId = _source
            local playerName = GetPlayerName(_source)
            local job = Config.Jobs[jobName].label
            local grade = ""
            local gradeNum = 0
            
            -- Récupérer le nom/prénom
            local firstName = updatedPlayer.get('firstName') or (updatedPlayer.variables and updatedPlayer.variables.firstName) or nil
            local lastName = updatedPlayer.get('lastName') or (updatedPlayer.variables and updatedPlayer.variables.lastName) or nil
            
            if firstName and lastName then
                playerName = firstName .. " " .. lastName
            elseif updatedPlayer.getName then
                playerName = updatedPlayer.getName() or GetPlayerName(_source)
            end
            
            -- Récupérer le grade après la mise à jour du job
            if updatedPlayer.job then
                -- Récupération du numéro de grade
                if type(updatedPlayer.job.grade) == "number" then
                    gradeNum = updatedPlayer.job.grade
                elseif type(updatedPlayer.job.grade) == "table" and updatedPlayer.job.grade.grade then
                    gradeNum = updatedPlayer.job.grade.grade
                elseif type(updatedPlayer.job.grade) == "string" then
                    gradeNum = tonumber(updatedPlayer.job.grade) or 0
                end

                -- Essayer d'abord grade_label (méthode la plus courante)
                if updatedPlayer.job.grade_label then
                    grade = updatedPlayer.job.grade_label
                elseif updatedPlayer.job.grade then
                    if type(updatedPlayer.job.grade) == "table" then
                        grade = updatedPlayer.job.grade.label or updatedPlayer.job.grade.name or ""
                    else
                        -- Si c'est juste un nombre, essayer de récupérer le label via ESX
                        local jobData = ESX.GetJob(updatedPlayer.job.name)
                        if jobData and jobData.grades then
                            local gradeData = jobData.grades[tostring(updatedPlayer.job.grade)]
                            if gradeData then
                                grade = gradeData.label or gradeData.name or ""
                            end
                        end
                    end
                end
                
                -- Récupérer l'image du grade si configurée
                local gradeImage = GetGradeImage(jobName, gradeNum)
                
            end
            
            -- Envoyer les informations au client pour le HUD
            TriggerClientEvent('hud:updatePlayerInfo', _source, playerId, playerName, job, grade, gradeNum, gradeImage)
        end)
    else
        print("^1[ERREUR]^7 Tentative de recrutement invalide par ID: " .. _source .. " pour le job: " .. tostring(jobName))
    end
end)

-- Événement pour retourner en civil
RegisterNetEvent('myJobSystem:setCivil')
AddEventHandler('myJobSystem:setCivil', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        -- On définit le job au civil (unemployed avec grade 0)
        xPlayer.setJob('unemployed', 0)
        
        -- Notification de succès
        TriggerClientEvent('esx:showNotification', _source, "Vous êtes maintenant en ~g~civil")
        
        -- Mettre à jour le HUD après retour en civil
        Citizen.SetTimeout(1000, function()
            -- Recharger les données du joueur pour obtenir les données mises à jour
            local updatedPlayer = ESX.GetPlayerFromId(_source)
            if not updatedPlayer then return end
            
            local playerId = _source
            local playerName = GetPlayerName(_source)
            local job = "Sans emploi"
            local grade = ""
            local gradeNum = 0
            
            -- Récupérer le nom/prénom
            local firstName = updatedPlayer.get('firstName') or (updatedPlayer.variables and updatedPlayer.variables.firstName) or nil
            local lastName = updatedPlayer.get('lastName') or (updatedPlayer.variables and updatedPlayer.variables.lastName) or nil
            
            if firstName and lastName then
                playerName = firstName .. " " .. lastName
            elseif updatedPlayer.getName then
                playerName = updatedPlayer.getName() or GetPlayerName(_source)
            end
            
            -- Si le joueur a un job (même unemployed), récupérer le grade
            if updatedPlayer.job then
                if Config.Jobs[updatedPlayer.job.name] then
                    job = Config.Jobs[updatedPlayer.job.name].label
                else
                    job = updatedPlayer.job.label or updatedPlayer.job.name or "Sans emploi"
                end

                -- Récupération du numéro de grade
                if type(updatedPlayer.job.grade) == "number" then
                    gradeNum = updatedPlayer.job.grade
                elseif type(updatedPlayer.job.grade) == "table" and updatedPlayer.job.grade.grade then
                    gradeNum = updatedPlayer.job.grade.grade
                elseif type(updatedPlayer.job.grade) == "string" then
                    gradeNum = tonumber(updatedPlayer.job.grade) or 0
                end

                -- Essayer d'abord grade_label (méthode la plus courante)
                if updatedPlayer.job.grade_label then
                    grade = updatedPlayer.job.grade_label
                elseif updatedPlayer.job.grade then
                    if type(updatedPlayer.job.grade) == "table" then
                        grade = updatedPlayer.job.grade.label or updatedPlayer.job.grade.name or ""
                    else
                        -- Si c'est juste un nombre, essayer de récupérer le label via ESX
                        local jobData = ESX.GetJob(updatedPlayer.job.name)
                        if jobData and jobData.grades then
                            local gradeData = jobData.grades[tostring(updatedPlayer.job.grade)]
                            if gradeData then
                                grade = gradeData.label or gradeData.name or ""
                            end
                        end
                    end
                end
                
                -- Récupérer l'image du grade si configurée (toujours appeler pour réinitialiser si pas d'image)
                local gradeImage = GetGradeImage(updatedPlayer.job.name, gradeNum)
                if gradeImage then
                    print(string.format("^2[HUD]^7 Image de grade trouvée pour %s grade %d: %s", updatedPlayer.job.name, gradeNum, gradeImage))
                else
                    print(string.format("^3[HUD]^7 Aucune image de grade pour %s grade %d", updatedPlayer.job.name, gradeNum))
                end
                
                -- Toujours envoyer gradeImage (même si nil) pour réinitialiser l'image dans le HUD
                TriggerClientEvent('hud:updatePlayerInfo', _source, playerId, playerName, job, grade, gradeNum, gradeImage)
            else
                -- Si pas de job, envoyer nil pour réinitialiser l'image
                TriggerClientEvent('hud:updatePlayerInfo', _source, playerId, playerName, job, grade, gradeNum, nil)
            end
        end)
    end
end)


-- ============================================
-- VALIDATION DES ARMES (Sécurisé)
-- ============================================

RegisterNetEvent('myJobSystem:requestWeaponPack')
AddEventHandler('myJobSystem:requestWeaponPack', function(packName, jobName)
    local _source = source

    -- Rate limiting
    if IsRateLimited(_source, "weaponPack", 2000) then
        TriggerClientEvent('esx:showNotification', _source, "~r~Attendez avant de réutiliser cette action")
        return
    end

    -- Validation des paramètres
    if type(packName) ~= "string" or type(jobName) ~= "string" then
        TriggerClientEvent('esx:showNotification', _source, "~r~Paramètres invalides")
        return
    end

    if not ValidateJobName(jobName) then
        TriggerClientEvent('esx:showNotification', _source, "~r~Job invalide")
        return
    end

    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        return
    end

    -- Vérifier que le joueur a le bon job (ou est staff)
    local isStaff = xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin'
    if not isStaff and (not xPlayer.job or xPlayer.job.name ~= jobName) then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas accès à ce job")
        LogAudit("WEAPON_DENIED", _source, nil, jobName, "Job incorrect - Pack: " .. packName)
        return
    end

    local jobConfig = Config.Jobs[jobName]
    if not jobConfig or not jobConfig.weaponPacks then
        TriggerClientEvent('esx:showNotification', _source, "~r~Aucune armurerie configurée")
        return
    end

    -- Trouver le pack d'armes et vérifier le grade
    local playerGrade = tonumber(xPlayer.job.grade) or 0
    local foundPack = nil
    local requiredGrade = nil

    for gradeLevel, packsAtGrade in pairs(jobConfig.weaponPacks) do
        if packsAtGrade[packName] then
            foundPack = packsAtGrade[packName]
            requiredGrade = tonumber(gradeLevel) or 0
            break
        end
    end

    if not foundPack then
        TriggerClientEvent('esx:showNotification', _source, "~r~Pack d'armes introuvable")
        return
    end

    -- Vérifier le grade (sauf pour les staffs)
    if not isStaff and playerGrade < requiredGrade then
        TriggerClientEvent('esx:showNotification', _source, "~r~Grade insuffisant pour ce pack")
        LogAudit("WEAPON_DENIED", _source, nil, jobName, "Grade insuffisant - Pack: " .. packName .. " (requis: " .. requiredGrade .. ", actuel: " .. playerGrade .. ")")
        return
    end

    -- Donner les armes au client
    TriggerClientEvent('myJobSystem:giveWeapons', _source, foundPack)
    LogAudit("WEAPON_GIVEN", _source, nil, jobName, "Pack: " .. packName)
end)

-- ============================================
-- VALIDATION DES VÉHICULES (Sécurisé)
-- ============================================

RegisterNetEvent('myJobSystem:requestVehicleSpawn')
AddEventHandler('myJobSystem:requestVehicleSpawn', function(vehicleModel, jobName)
    local _source = source

    -- Rate limiting
    if IsRateLimited(_source, "vehicleSpawn", 3000) then
        TriggerClientEvent('esx:showNotification', _source, "~r~Attendez avant de réutiliser cette action")
        return
    end

    -- Validation des paramètres
    if type(vehicleModel) ~= "string" or type(jobName) ~= "string" then
        TriggerClientEvent('esx:showNotification', _source, "~r~Paramètres invalides")
        return
    end

    if not ValidateJobName(jobName) then
        TriggerClientEvent('esx:showNotification', _source, "~r~Job invalide")
        return
    end

    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        return
    end

    -- Vérifier que le joueur a le bon job (ou est staff)
    local isStaff = xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin'
    if not isStaff and (not xPlayer.job or xPlayer.job.name ~= jobName) then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas accès à ce job")
        LogAudit("VEHICLE_DENIED", _source, nil, jobName, "Job incorrect - Model: " .. vehicleModel)
        return
    end

    local jobConfig = Config.Jobs[jobName]
    if not jobConfig or not jobConfig.vehicles or not jobConfig.garage then
        TriggerClientEvent('esx:showNotification', _source, "~r~Aucun garage configuré")
        return
    end

    -- Vérifier que le modèle est dans la liste des véhicules autorisés
    local isAuthorized = false
    for category, vehicles in pairs(jobConfig.vehicles) do
        for _, vehicle in ipairs(vehicles) do
            if vehicle.model == vehicleModel then
                isAuthorized = true
                break
            end
        end
        if isAuthorized then break end
    end

    if not isAuthorized then
        TriggerClientEvent('esx:showNotification', _source, "~r~Véhicule non autorisé")
        LogAudit("VEHICLE_DENIED", _source, nil, jobName, "Véhicule non autorisé: " .. vehicleModel)
        return
    end

    -- Envoyer les informations de spawn au client
    local spawnPoint = jobConfig.garage.spawnPoint or jobConfig.garage.spawn
    TriggerClientEvent('myJobSystem:spawnVehicleConfirmed', _source, vehicleModel, spawnPoint)
    LogAudit("VEHICLE_SPAWNED", _source, nil, jobName, "Model: " .. vehicleModel)
end)

-- ============================================
-- NETTOYAGE À LA DÉCONNEXION
-- ============================================

AddEventHandler('playerDropped', function(reason)
    local _source = source
    -- Nettoyage du rate limiter
    RateLimiters[_source] = nil
end)

-- ============================================
-- MENU ADMIN
-- ============================================

-- Fonction helper pour récupérer les stats admin
local function GetAdminStats(playerSource)
    local _source = playerSource or source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then
        return
    end
    
    -- Vérifier les permissions admin
    local isAdmin = false
    if Config.Admin.enabled then
        for _, adminGroup in ipairs(Config.Admin.groups) do
            if xPlayer.getGroup() == adminGroup then
                isAdmin = true
                break
            end
        end
    end
    
    if not isAdmin then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas les permissions")
        return
    end
    
    print("^2[ADMIN MENU SERVER]^7 Début de la récupération des stats pour le joueur " .. tostring(_source))
    
    -- Récupérer les statistiques de tous les jobs
    local stats = {}
    local jobsList = {}
    local jobsProcessed = 0
    local totalJobs = 0
    
    -- Compter le nombre total de jobs
    for _ in pairs(Config.Jobs) do
        totalJobs = totalJobs + 1
    end
    
    print("^2[ADMIN MENU SERVER]^7 Nombre total de jobs à traiter:", totalJobs)
    
    for jobName, jobConfig in pairs(Config.Jobs) do
        local onlineCount = 0
        
        print(string.format("^3[ADMIN MENU SERVER]^7 Traitement du job: %s", jobName))
        
        -- Compter les joueurs en ligne
        local xPlayers = ESX.GetPlayers()
        for _, playerId in ipairs(xPlayers) do
            local xTarget = ESX.GetPlayerFromId(playerId)
            if xTarget and xTarget.job and xTarget.job.name == jobName then
                onlineCount = onlineCount + 1
            end
        end
        
        print(string.format("^3[ADMIN MENU SERVER]^7 Job %s: %d joueurs en ligne", jobName, onlineCount))
        
        -- Compter les joueurs hors ligne depuis la base de données
        exports.oxmysql:query('SELECT COUNT(*) as count FROM users WHERE job = ?', {jobName}, function(result)
            jobsProcessed = jobsProcessed + 1
            
            local offlineCount = 0
            if result and result[1] then
                offlineCount = result[1].count - onlineCount
                if offlineCount < 0 then offlineCount = 0 end
            end
            
            print(string.format("^3[ADMIN MENU SERVER]^7 Job %s traité: online=%d, offline=%d, total=%d", 
                jobName, onlineCount, offlineCount, onlineCount + offlineCount))
            
            stats[jobName] = {
                label = jobConfig.label,
                online = onlineCount,
                offline = offlineCount,
                total = onlineCount + offlineCount
            }
            
            jobsList[jobName] = {
                label = jobConfig.label,
                color = jobConfig.color
            }
            
            -- Envoyer les stats quand tous les jobs sont traités
            if jobsProcessed >= totalJobs then
                print(string.format("^2[ADMIN MENU SERVER]^7 Tous les jobs traités (%d/%d)", jobsProcessed, totalJobs))
                print("^2[ADMIN MENU SERVER]^7 Préparation de l'envoi des stats au client " .. tostring(_source))
                print("^2[ADMIN MENU SERVER]^7 Nombre de stats à envoyer:", #stats)
                local statsCount = 0
                for k, v in pairs(stats) do
                    statsCount = statsCount + 1
                end
                print("^2[ADMIN MENU SERVER]^7 Total de stats (pairs):", statsCount)
                
                Citizen.SetTimeout(100, function()
                    print("^2[ADMIN MENU SERVER]^7 Envoi des stats au client " .. tostring(_source))
                    TriggerClientEvent('myJobSystem:receiveAdminStats', _source, stats, jobsList)
                end)
            end
        end)
    end
end

-- Event pour obtenir les statistiques de tous les jobs (peut être appelé depuis le client)
RegisterNetEvent('myJobSystem:getAdminStats')
AddEventHandler('myJobSystem:getAdminStats', function()
    GetAdminStats(source)
end)

-- ============================================
-- COMMANDE ADMIN (Sécurisée)
-- ============================================

-- Commande pour ouvrir le menu admin
RegisterCommand(Config.Admin.command or 'jobadmin', function(source, args, rawCommand)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then
        return
    end
    
    -- Vérifier les permissions admin
    local isAdmin = false
    if Config.Admin.enabled then
        for _, adminGroup in ipairs(Config.Admin.groups) do
            if xPlayer.getGroup() == adminGroup then
                isAdmin = true
                break
            end
        end
    end
    
    if not isAdmin then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas les permissions")
        return
    end
    
    -- Appeler directement la fonction pour récupérer les stats
    GetAdminStats(_source)
end, false)

RegisterCommand('reloadjobs', function(source, args, rawCommand)
    -- Vérification ACE pour les joueurs (pas la console)
    if source ~= 0 then
        if not IsPlayerAceAllowed(source, "command.reloadjobs") then
            TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas la permission")
            return
        end
    end

    exports.oxmysql:query('SELECT * FROM jobs', {}, function(jobs)
        if not jobs then
            print("^1[ERREUR]^7 Impossible de charger les jobs depuis la base de données")
            return
        end

        for _, job in ipairs(jobs) do
            ESX.Jobs[job.name] = {
                label = job.label,
                grades = {}
            }
        end

        exports.oxmysql:query('SELECT * FROM job_grades', {}, function(grades)
            if not grades then
                print("^1[ERREUR]^7 Impossible de charger les grades depuis la base de données")
                return
            end

            for _, grade in ipairs(grades) do
                if ESX.Jobs[grade.job_name] then
                    ESX.Jobs[grade.job_name].grades[grade.grade] = {
                        label = grade.label,
                        salary = grade.salary
                    }
                end
            end

            print('^2[JOBS]^7 Jobs rechargés depuis la database')
            if source ~= 0 then
                TriggerClientEvent('esx:showNotification', source, "~g~Jobs rechargés")
            end
        end)
    end)
end, true)

-- Fonction helper pour envoyer la liste mise à jour des employés (avec employés hors ligne)
local function SendUpdatedEmployeesList(source, jobName, includeOffline)
    includeOffline = includeOffline or false
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not xPlayer.job or xPlayer.job.name ~= jobName then
        return
    end
    
    local jobConfig = Config.Jobs[jobName]
    if not jobConfig then
        return
    end
    
    local employees = {}
    local onlinePlayerIds = {}
    local xPlayers = ESX.GetPlayers()
    
    -- Récupérer les employés en ligne
    for _, playerId in ipairs(xPlayers) do
        local xTarget = ESX.GetPlayerFromId(playerId)
        if xTarget and xTarget.job and xTarget.job.name == jobName then
            onlinePlayerIds[playerId] = true
            local targetGrade = tonumber(xTarget.job.grade) or 0
            local targetGradeLabel = xTarget.job.grade_label or "Grade " .. targetGrade
            local targetName = GetPlayerName(playerId)
            
            local firstName = xTarget.get('firstName') or (xTarget.variables and xTarget.variables.firstName) or nil
            local lastName = xTarget.get('lastName') or (xTarget.variables and xTarget.variables.lastName) or nil
            if firstName and lastName then
                targetName = firstName .. " " .. lastName
            end
            
            local targetGradeImage = GetGradeImage(jobName, targetGrade)
            
            table.insert(employees, {
                id = playerId,
                name = targetName,
                grade = targetGrade,
                gradeLabel = targetGradeLabel,
                gradeImage = targetGradeImage,
                online = true
            })
        end
    end
    
    -- Récupérer les employés hors ligne depuis la base de données si demandé
    if includeOffline then
        exports.oxmysql:query('SELECT identifier, firstname, lastname, job, job_grade FROM users WHERE job = ?', {jobName}, function(offlineEmployees)
            if offlineEmployees then
                for _, offlineEmp in ipairs(offlineEmployees) do
                    -- Vérifier que ce n'est pas un joueur en ligne (déjà ajouté)
                    local isOnline = false
                    for _, onlineEmp in ipairs(employees) do
                        -- Comparer par identifier si possible
                        local onlinePlayer = ESX.GetPlayerFromId(onlineEmp.id)
                        if onlinePlayer and onlinePlayer.identifier == offlineEmp.identifier then
                            isOnline = true
                            break
                        end
                    end
                    
                    if not isOnline then
                        local targetGrade = tonumber(offlineEmp.job_grade) or 0
                        local targetGradeLabel = "Grade " .. targetGrade
                        local jobData = ESX.Jobs[jobName]
                        if jobData and jobData.grades and jobData.grades[tostring(targetGrade)] then
                            targetGradeLabel = jobData.grades[tostring(targetGrade)].label or targetGradeLabel
                        end
                        
                        local targetName = (offlineEmp.firstname or "") .. " " .. (offlineEmp.lastname or "")
                        if targetName == " " then targetName = "Joueur #" .. offlineEmp.identifier end
                        
                        local targetGradeImage = GetGradeImage(jobName, targetGrade)
                        
                        table.insert(employees, {
                            id = offlineEmp.identifier, -- Utiliser identifier pour les hors ligne
                            name = targetName,
                            grade = targetGrade,
                            gradeLabel = targetGradeLabel,
                            gradeImage = targetGradeImage,
                            online = false
                        })
                    end
                end
            end
            
            -- Envoyer la liste complète (en ligne + hors ligne)
            TriggerClientEvent('myJobSystem:receiveEmployees', source, employees, jobName, jobConfig.label, jobConfig.color)
        end)
    else
        -- Envoyer seulement les employés en ligne
        TriggerClientEvent('myJobSystem:receiveEmployees', source, employees, jobName, jobConfig.label, jobConfig.color)
    end
end

-- Event pour obtenir la liste des employés
RegisterNetEvent('myJobSystem:getEmployees')
AddEventHandler('myJobSystem:getEmployees', function(jobName)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
        return
    end
    
    if not xPlayer.job or xPlayer.job.name ~= jobName then
        return
    end
    
    local jobConfig = Config.Jobs[jobName]
    if not jobConfig then
        print("^1[ERREUR TSPD]^7 Configuration introuvable pour le job: " .. tostring(jobName))
        return
    end
    
    local bossGrade = jobConfig.bossGrade or 2
    local playerGrade = tonumber(xPlayer.job.grade) or 0
    
    if playerGrade < bossGrade then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas le grade requis")
        return
    end
    
    -- Utiliser la fonction helper qui gère aussi les employés hors ligne
    SendUpdatedEmployeesList(_source, jobName, true) -- true = inclure les employés hors ligne
end)

-- Event pour promouvoir un employé
RegisterNetEvent('myJobSystem:promoteEmployee')
AddEventHandler('myJobSystem:promoteEmployee', function(targetId, jobName)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then
        print("^1[ERREUR TSPD]^7 Joueur source introuvable pour promoteEmployee")
        return
    end
    
    -- Convertir targetId en nombre si nécessaire
    targetId = tonumber(targetId)
    if not targetId then
        print("^1[ERREUR TSPD]^7 ID invalide lors de la promotion: " .. tostring(targetId))
        TriggerClientEvent('esx:showNotification', _source, "~r~ID invalide")
        return
    end
    
    local xTarget = ESX.GetPlayerFromId(targetId)
    if not xPlayer or not xTarget then
        TriggerClientEvent('esx:showNotification', _source, "~r~Joueur introuvable")
        return
    end
    
    -- Vérifier les permissions
    if not xPlayer.job or xPlayer.job.name ~= jobName then
        return
    end
    
    local jobConfig = Config.Jobs[jobName]
    if not jobConfig then
        print("^1[ERREUR TSPD]^7 Configuration introuvable pour le job: " .. tostring(jobName))
        return
    end
    
    local bossGrade = jobConfig.bossGrade or 2
    local playerGrade = tonumber(xPlayer.job.grade) or 0
    
    if playerGrade < bossGrade then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas le grade requis")
        return
    end
    
    -- Vérifier que la cible a le même job
    if not xTarget.job or xTarget.job.name ~= jobName then
        TriggerClientEvent('esx:showNotification', _source, "~r~Ce joueur n'est pas membre de ce métier")
        return
    end
    
    -- Récupérer le grade maximum du job
    local maxGrade = 0
    local jobData = ESX.Jobs[jobName]
    if jobData and jobData.grades then
        for gradeNum, _ in pairs(jobData.grades) do
            local num = tonumber(gradeNum)
            if num and num > maxGrade then
                maxGrade = num
            end
        end
    end
    
    local currentGrade = tonumber(xTarget.job.grade) or 0
    if currentGrade >= maxGrade then
        TriggerClientEvent('esx:showNotification', _source, "~r~Ce joueur est déjà au grade maximum")
        return
    end
    
    -- Promouvoir
    xTarget.setJob(jobName, currentGrade + 1)
    TriggerClientEvent('esx:showNotification', _source, "~g~Joueur promu")
    TriggerClientEvent('esx:showNotification', targetId, "~g~Vous avez été promu")
    
    -- Renvoyer la liste mise à jour au client (délai pour que ESX mette à jour les données)
    Citizen.SetTimeout(200, function()
        SendUpdatedEmployeesList(_source, jobName)
    end)
end)

-- Event pour rétrograder un employé
RegisterNetEvent('myJobSystem:demoteEmployee')
AddEventHandler('myJobSystem:demoteEmployee', function(targetId, jobName)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    -- Convertir targetId en nombre si nécessaire
    targetId = tonumber(targetId)
    if not targetId then
        TriggerClientEvent('esx:showNotification', _source, "~r~ID invalide")
        return
    end
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xPlayer or not xTarget then
        TriggerClientEvent('esx:showNotification', _source, "~r~Joueur introuvable")
        return
    end
    
    -- Vérifier les permissions
    if not xPlayer.job or xPlayer.job.name ~= jobName then
        return
    end
    
    local jobConfig = Config.Jobs[jobName]
    if not jobConfig then
        return
    end
    
    local bossGrade = jobConfig.bossGrade or 2
    local playerGrade = tonumber(xPlayer.job.grade) or 0
    
    if playerGrade < bossGrade then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas le grade requis")
        return
    end
    
    -- Vérifier que la cible a le même job
    if not xTarget.job or xTarget.job.name ~= jobName then
        TriggerClientEvent('esx:showNotification', _source, "~r~Ce joueur n'est pas membre de ce métier")
        return
    end
    
    local currentGrade = tonumber(xTarget.job.grade) or 0
    if currentGrade <= 0 then
        TriggerClientEvent('esx:showNotification', _source, "~r~Ce joueur est déjà au grade minimum")
        return
    end
    
    -- Rétrograder
    local oldGrade = currentGrade
    xTarget.setJob(jobName, currentGrade - 1)
    
    -- Notifications
    if Config.Notifications.enabled and Config.Notifications.demotion then
        TriggerClientEvent('esx:showNotification', _source, "~y~Joueur rétrogradé")
        TriggerClientEvent('esx:showNotification', targetId, "~r~Vous avez été rétrogradé au grade " .. (currentGrade - 1))
    end
    
    -- Log d'audit
    LogAudit("DEMOTION", _source, targetId, jobName, "Grade " .. oldGrade .. " -> " .. (currentGrade - 1))
    
    -- Renvoyer la liste mise à jour au client (délai pour que ESX mette à jour les données)
    Citizen.SetTimeout(200, function()
        SendUpdatedEmployeesList(_source, jobName, true)
    end)
end)

-- Event pour licencier un employé
RegisterNetEvent('myJobSystem:fireEmployee')
AddEventHandler('myJobSystem:fireEmployee', function(targetId, jobName)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    -- Convertir targetId en nombre si nécessaire
    targetId = tonumber(targetId)
    if not targetId then
        TriggerClientEvent('esx:showNotification', _source, "~r~ID invalide")
        return
    end
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xPlayer or not xTarget then
        TriggerClientEvent('esx:showNotification', _source, "~r~Joueur introuvable")
        return
    end
    
    -- Vérifier les permissions
    if not xPlayer.job or xPlayer.job.name ~= jobName then
        return
    end
    
    local jobConfig = Config.Jobs[jobName]
    if not jobConfig then
        return
    end
    
    local bossGrade = jobConfig.bossGrade or 2
    local playerGrade = tonumber(xPlayer.job.grade) or 0
    
    if playerGrade < bossGrade then
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas le grade requis")
        return
    end
    
    -- Vérifier que la cible a le même job
    if not xTarget.job or xTarget.job.name ~= jobName then
        TriggerClientEvent('esx:showNotification', _source, "~r~Ce joueur n'est pas membre de ce métier")
        return
    end
    
    -- Licencier (remettre en unemployed)
    local oldGrade = tonumber(xTarget.job.grade) or 0
    xTarget.setJob('unemployed', 0)
    
    -- Notifications
    if Config.Notifications.enabled and Config.Notifications.fire then
        TriggerClientEvent('esx:showNotification', _source, "~r~Joueur licencié")
        TriggerClientEvent('esx:showNotification', targetId, "~r~Vous avez été licencié")
    end
    
    -- Log d'audit
    LogAudit("FIRE", _source, targetId, jobName, "Grade " .. oldGrade .. " -> unemployed")
    
    -- Renvoyer la liste mise à jour au client (délai pour que ESX mette à jour les données)
    Citizen.SetTimeout(200, function()
        SendUpdatedEmployeesList(_source, jobName, true)
    end)
end)