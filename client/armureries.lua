-- Variable globale pour stocker les packs disponibles (utilisée comme fallback)
local currentArmureriePacks = {}

-- Callback NUI pour demander un pack d'armes (SÉCURISÉ - validation serveur)
RegisterNUICallback('giveWeaponPack', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false

    -- Debug complet des données reçues
    print("^3[ARMURERIE DEBUG]^7 Données complètes reçues du NUI:")
    for k, v in pairs(data) do
        print("^3[ARMURERIE DEBUG]^7   " .. tostring(k) .. " = " .. tostring(v) .. " (type: " .. type(v) .. ")")
    end

    -- Récupérer le jobName (depuis data ou PlayerData)
    local jobName = data.jobName or (PlayerData.job and PlayerData.job.name) or ""
    
    -- Récupérer le packName
    local packName = data.packName or ""
    
    -- Si l'ancien format est utilisé (weapons au lieu de packName), chercher le nom du pack
    if packName == "" and data.weapons and type(data.weapons) == "table" then
        print("^3[ARMURERIE DEBUG]^7 Ancien format détecté (weapons), recherche du nom du pack...")
        
        -- Chercher dans currentArmureriePacks d'abord (plus rapide)
        for storedPackName, storedPack in pairs(currentArmureriePacks) do
            -- Comparer les armes (vérifier si c'est le même pack)
            local match = true
            local receivedWeaponNames = {}
            for _, weapon in pairs(data.weapons) do
                if weapon.name then
                    receivedWeaponNames[weapon.name] = true
                end
            end
            
            for _, weapon in pairs(storedPack) do
                if weapon.name and not receivedWeaponNames[weapon.name] then
                    match = false
                    break
                end
            end
            
            if match then
                packName = storedPackName
                print("^2[ARMURERIE DEBUG]^7 Pack trouvé dans le cache: " .. packName)
                break
            end
        end
        
        -- Si pas trouvé dans le cache, chercher dans la config
        if packName == "" and jobName ~= "" and Config.Jobs[jobName] and Config.Jobs[jobName].weaponPacks then
            local playerGrade = tonumber((PlayerData.job and PlayerData.job.grade) or 0) or 0
            local isStaff = IsPlayerStaff()
            
            -- Parcourir les packs pour trouver celui qui correspond
            for gradeLevel, packsAtGrade in pairs(Config.Jobs[jobName].weaponPacks) do
                local gradeNum = tonumber(gradeLevel) or 0
                if isStaff or playerGrade >= gradeNum then
                    for packNameKey, packContent in pairs(packsAtGrade) do
                        -- Comparer les armes
                        local receivedWeaponNames = {}
                        for _, weapon in pairs(data.weapons) do
                            if weapon.name then
                                receivedWeaponNames[weapon.name] = true
                            end
                        end
                        
                        local match = true
                        for _, weapon in pairs(packContent) do
                            if weapon.name and not receivedWeaponNames[weapon.name] then
                                match = false
                                break
                            end
                        end
                        
                        if match then
                            packName = packNameKey
                            print("^2[ARMURERIE DEBUG]^7 Pack trouvé dans la config: " .. packName)
                            break
                        end
                    end
                    if packName ~= "" then break end
                end
            end
        end
    end

    -- Debug
    print("^3[ARMURERIE DEBUG]^7 packName: '" .. tostring(packName) .. "' | jobName: '" .. tostring(jobName) .. "'")
    print("^3[ARMURERIE DEBUG]^7 PlayerData.job: " .. tostring(PlayerData.job and PlayerData.job.name or "nil"))

    if packName == "" or jobName == "" then
        print("^1[ARMURERIE ERREUR]^7 Données manquantes - packName: '" .. packName .. "' jobName: '" .. jobName .. "'")
        ESX.ShowNotification("~r~Erreur: données invalides")
        cb('ok')
        return
    end

    TriggerServerEvent('myJobSystem:requestWeaponPack', packName, jobName)
    cb('ok')
end)

-- Event pour stocker les packs disponibles quand le menu s'ouvre
RegisterNetEvent('myJobSystem:storeArmureriePacks')
AddEventHandler('myJobSystem:storeArmureriePacks', function(packs)
    currentArmureriePacks = packs or {}

    print("^2[ARMURERIE]^7 Packs stockés: " .. tostring(#currentArmureriePacks) .. " packs")
end)

-- Handler pour recevoir les armes validées par le serveur
RegisterNetEvent('myJobSystem:giveWeapons')
AddEventHandler('myJobSystem:giveWeapons', function(weapons)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)

    if weapons and type(weapons) == "table" then
        for _, weapon in pairs(weapons) do
            if weapon.name then
                local weaponHash = GetHashKey(weapon.name)
                GiveWeaponToPed(ped, weaponHash, weapon.ammo or 250, false, true)
            end
        end
        ESX.ShowNotification("~g~Équipement reçu")
    else
        ESX.ShowNotification("~r~Erreur lors de la réception de l'équipement")
    end
end)