-- Fonction pour vérifier si le joueur est staff
function IsPlayerStaff()
    if not PlayerData or not PlayerData.group then
        return false
    end
    
    for _, staffGroup in ipairs(Config.StaffGroups) do
        if PlayerData.group == staffGroup then
            return true
        end
    end
    
    return false
end

-- Fonction pour vérifier si le joueur peut gérer les employés (grade >= bossGrade)
function CanManageEmployees(jobName)
    if IsPlayerStaff() then return true end
    if not PlayerData.job or PlayerData.job.name ~= jobName then return false end
    local jobConfig = Config.Jobs[jobName]
    if not jobConfig or not jobConfig.bossGrade then return false end
    local playerGrade = tonumber(PlayerData.job.grade) or 0
    return playerGrade >= jobConfig.bossGrade
end

-- Fonction pour afficher le texte d'aide
function ShowHelpText(text)
    -- Ancienne méthode native, on redirige vers le custom
    ShowCustomHelpNotification(text)
end

-- Gestion de l'affichage de la notification d'aide (NUI)
function ShowCustomHelpNotification(text)
    SendNUIMessage({
        action = "showHelpNotification",
        text = text
    })
end

function HideCustomHelpNotification()
    SendNUIMessage({ action = "hideHelpNotification" })
end

-- Gestion des armes (Native - No Inventory)
function SetPlayerLoadout(weapons)
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    
    if weapons then
        for _, v in pairs(weapons) do
            local hash = GetHashKey(v.name)
            GiveWeaponToPed(ped, hash, v.ammo or 250, false, true)
        end
        ESX.ShowNotification("Équipement reçu.")
    else
        ESX.ShowNotification("Armes déposées.")
    end
end

-- Fonction pour convertir les noms vMenu vers skinchanger
function ConvertUniformToSkinchanger(vMenuUniform)
    local skin = {}
    local mapping = {
        ['mask'] = 'mask',
        ['arms'] = 'arms',
        ['pants'] = 'pants',
        ['shoes'] = 'shoes',
        ['bags'] = 'bags',
        ['chain'] = 'chain',
        ['undershirt'] = 'tshirt',
        ['armor'] = 'bproof',
        ['decals'] = 'decals',
        ['jacket'] = 'torso',
        ['helmet'] = 'helmet',
        ['glasses'] = 'glasses',
        ['ears'] = 'ears'
    }

    for component, data in pairs(vMenuUniform) do
        local skinKey = mapping[component]
        if skinKey then
            -- Gestion du format {id=X, txt=Y}
            if type(data) == 'table' and data.id then
                skin[skinKey .. '_1'] = data.id
                skin[skinKey .. '_2'] = data.txt or 0
            else
                -- Rétrocompatibilité ou format simple (non utilisé ici mais au cas où)
                -- Si data est juste un nombre, on assume que c'est l'ID et texture 0
                -- Mais avec la nouvelle config, c'est toujours une table
            end
        end
    end
    
    return skin
end

-- Callback pour fermer le focus NUI
RegisterNUICallback('closeMenu', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)