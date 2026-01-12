RegisterNUICallback('giveWeaponPack', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    
    local ped = PlayerPedId()
    RemoveAllPedWeapons(ped, true)
    
    -- Donner les armes nativement (No-Inventory)
    for _, weapon in pairs(data.weapons) do
        local weaponHash = GetHashKey(weapon.name)
        GiveWeaponToPed(ped, weaponHash, weapon.ammo or 250, false, true)
    end
    
    ESX.ShowNotification("~g~Équipement reçu")
    cb('ok')
end)