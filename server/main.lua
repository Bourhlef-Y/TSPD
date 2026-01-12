ESX = exports["es_extended"]:getSharedObject()

-- Fonction helper pour récupérer l'image du grade
local function GetGradeImage(jobName, gradeNum)
    if Config.Jobs[jobName] and Config.Jobs[jobName].gradeImages then
        return Config.Jobs[jobName].gradeImages[gradeNum]
    end
    return nil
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
                
                -- Récupérer l'image du grade si configurée
                gradeImage = GetGradeImage(xPlayer.job.name, gradeNum)
                if gradeImage then
                    print(string.format("^2[HUD]^7 Image de grade trouvée pour %s grade %d: %s", xPlayer.job.name, gradeNum, gradeImage))
                end
            end
        end
        
        -- Envoyer les informations au client pour le HUD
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
                
                -- Récupérer l'image du grade si configurée
                local gradeImage = GetGradeImage(updatedPlayer.job.name, gradeNum)
                
            end
            
            -- Envoyer les informations au client pour le HUD
            TriggerClientEvent('hud:updatePlayerInfo', _source, playerId, playerName, job, grade, gradeNum, gradeImage)
        end)
    end
end)

-- Actions F6 (Agnostic - peuvent être étendues par d'autres scripts)
RegisterNetEvent('myJobSystem:handcuff')
AddEventHandler('myJobSystem:handcuff', function(targetId)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if xPlayer and xTarget and xPlayer.job and Config.Jobs[xPlayer.job.name] then
        -- Animation pour le policier
        TriggerClientEvent('myJobSystem:handcuffAnim', _source)
        
        -- Event générique pour que d'autres scripts puissent l'écouter
        TriggerClientEvent('myJobSystem:handcuffPlayer', targetId, _source)
        TriggerClientEvent('esx:showNotification', _source, "~g~Joueur menotté/démenotté")
    end
end)

RegisterNetEvent('myJobSystem:search')
AddEventHandler('myJobSystem:search', function(targetId)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if xPlayer and xTarget and xPlayer.job and Config.Jobs[xPlayer.job.name] then
        -- Event générique pour que d'autres scripts puissent l'écouter
        TriggerClientEvent('myJobSystem:searchPlayer', targetId, _source)
        TriggerClientEvent('esx:showNotification', _source, "~b~Fouille terminée")
        -- Ici, tu peux ajouter la logique de fouille (inventaire, argent, etc.)
    end
end)

RegisterNetEvent('myJobSystem:escort')
AddEventHandler('myJobSystem:escort', function(targetId)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if xPlayer and xTarget and xPlayer.job and Config.Jobs[xPlayer.job.name] then
        -- Event générique pour que d'autres scripts puissent l'écouter
        TriggerClientEvent('myJobSystem:escortPlayer', targetId, _source)
        TriggerClientEvent('esx:showNotification', _source, "~b~Escorte du joueur")
    end
end)

RegisterNetEvent('myJobSystem:putInVehicle')
AddEventHandler('myJobSystem:putInVehicle', function(targetId)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if xPlayer and xTarget and xPlayer.job and Config.Jobs[xPlayer.job.name] then
        TriggerClientEvent('myJobSystem:putInVehicle', targetId)
    end
end)

RegisterNetEvent('myJobSystem:outOfTheVehicle')
AddEventHandler('myJobSystem:outOfTheVehicle', function(targetId)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if xPlayer and xTarget and xPlayer.job and Config.Jobs[xPlayer.job.name] then
        TriggerClientEvent('myJobSystem:outOfTheVehicle', targetId)
    end
end)

RegisterNetEvent('myJobSystem:identityCard')
AddEventHandler('myJobSystem:identityCard', function(targetId)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if xPlayer and xTarget and xPlayer.job and Config.Jobs[xPlayer.job.name] then
        -- Si jsfour-idcard est présent, on l'utilise (décommentez si besoin)
        -- TriggerClientEvent('jsfour-idcard:open', _source, targetId)
        
        -- Sinon affichage notification
        local name = xTarget.getName()
        local dob = xTarget.get('dateofbirth')
        local height = xTarget.get('height')
        local sex = xTarget.get('sex')
        
        local info = string.format("Nom: %s\nNé le: %s\nTaille: %s\nSexe: %s", name, dob, height, sex)
        TriggerClientEvent('esx:showNotification', _source, info)
    end
end)

-- Optionnel : Logique de déconnexion
AddEventHandler('playerDropped', function(reason)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        -- Nettoyage : Les armes sont retirées automatiquement par le client
        -- Le client s'occupe du nettoyage des armes et vêtements
        -- On peut ajouter d'autres nettoyages SQL ici si nécessaire
    end
end)

-- Commande de débogage pour recharger les jobs depuis la base de données
RegisterCommand('reloadjobs', function(source, args, rawCommand)
    exports.oxmysql:query('SELECT * FROM jobs', {}, function(jobs)
        for _, job in ipairs(jobs) do
            ESX.Jobs[job.name] = {
                label = job.label,
                grades = {}
            }
        end

        exports.oxmysql:query('SELECT * FROM job_grades', {}, function(grades)
            for _, grade in ipairs(grades) do
                if ESX.Jobs[grade.job_name] then
                    ESX.Jobs[grade.job_name].grades[grade.grade] = {
                        label = grade.label,
                        salary = grade.salary
                    }
                end
            end

            print('^2[JOBS]^7 Jobs rechargés depuis la database')
        end)
    end)
end, true) -- true = commande console seulement (admin)