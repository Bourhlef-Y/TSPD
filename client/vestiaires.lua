-- Callback pour mettre une tenue (uniforme ou civile)
RegisterNUICallback('putUniform', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    
    local jobName = data.jobName or (PlayerData.job and PlayerData.job.name) or nil
    local playerGrade = tonumber((PlayerData.job and PlayerData.job.grade) or 0) or 0
    local uniformName = data.uniformName
    local foundUniformData = nil
    local isStaff = IsPlayerStaff()
    
    -- Pour les staffs, on peut utiliser le jobName passé en paramètre
    if not jobName and isStaff then
        -- Si staff sans job, utiliser le premier job configuré (par défaut)
        for k, v in pairs(Config.Jobs) do
            jobName = k
            break
        end
    end
    
    if jobName and Config.Jobs[jobName] and Config.Jobs[jobName].uniforms then
        if isStaff then
            -- Staff : chercher dans TOUS les grades
            for gradeLevel, uniformsAtGrade in pairs(Config.Jobs[jobName].uniforms) do
                if uniformsAtGrade[uniformName] then
                    foundUniformData = uniformsAtGrade[uniformName]
                    break
                end
            end
        else
            -- Non-staff : chercher la tenue en partant du grade actuel et en descendant vers 0
            for i = playerGrade, 0, -1 do
                if Config.Jobs[jobName].uniforms[i] and Config.Jobs[jobName].uniforms[i][uniformName] then
                    foundUniformData = Config.Jobs[jobName].uniforms[i][uniformName]
                    break
                end
            end
        end
    end

    if foundUniformData then
        local uniformData = foundUniformData
        
        -- Charger l'uniforme configuré (que ce soit BAC ou Police Secours)
        TriggerEvent('skinchanger:getSkin', function(skin)
            local rawClothes = (skin.sex == 0) and uniformData.male or uniformData.female
            
            if rawClothes then
                -- Conversion des noms vMenu vers skinchanger
                local clothes = ConvertUniformToSkinchanger(rawClothes)
                TriggerEvent('skinchanger:loadClothes', skin, clothes)
                ESX.ShowNotification("~g~" .. uniformName .. " équipé")
            else
                ESX.ShowNotification("~r~Pas de configuration pour ce sexe")
            end
        end)
    else
        ESX.ShowNotification("~r~Tenue introuvable ou non accessible")
    end
    
    cb('ok')
end)

-- Callback pour retirer l'uniforme (retour en tenue civile)
RegisterNUICallback('removeUniform', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    
    -- Retirer les vêtements : remettre la tenue de base sauvegardée (sans retirer les armes)
    ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
        TriggerEvent('skinchanger:loadSkin', skin)
    end)
    
    ESX.ShowNotification("~y~Tenue de base récupérée")
    
    cb('ok')
end)