Config = {}
Config.DrawDistance = 3.0
Config.Debug = false -- Active les markers pour voir tous les points configurés
Config.UseOxTarget = true -- Utilise ox_target pour les interactions (si disponible, sinon utilise le système par défaut)

-- Groupes staff qui ont accès à tout (tenues, véhicules, armes) peu importe le grade
Config.StaffGroups = {
    'admin',
    'superadmin',
    'moderator',
    'staff'
    -- Ajoutez ici les groupes staff de votre serveur
}

Config.Jobs = {
    ['police'] = {
        label = "Police Nationale",
        color = "#1e40af",
        accueil = vector3(440.01260375977,-979.78063964844,29.933605194092),
        vestiaire = vector3(454.20205688477,-988.43896484375,29.933605194092),
        armurerie = vector3(452.0920715332,-980.10858154297,29.933605194092),
        garage = {
            spawn = vector4(441.876923, -1013.696716, 27.622681, 181.417328), -- Point d'interaction
            spawnPoint = vector4(443.050537, -1018.048340, 28.656372, 85.039368), -- Point de sortie du véhicule
            deletePoint = vector3(429.204407, -1017.441772, 28.926025) -- Point de rentrée du véhicule
        },
        weaponPacks = {
            [0] = { -- Grade 0
                ["Police Secours"] = {
                    {name = "WEAPON_PISTOL", ammo = 100},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [1] = { -- Grade 1
                ["BMO / VTT"] = {
                    {name = "WEAPON_PISTOL", ammo = 100},
                    {name = "WEAPON_CARBINERIFLE", ammo = 150},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [2] = { -- Grade 2
                ["BAC / BAC75N"] = {
                    {name = "WEAPON_COMBATPISTOL", ammo = 150},
                    {name = "WEAPON_SMG", ammo = 200},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 50},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [3] = { -- Grade 3
                ["BRI/RAID"] = {
                    {name = "WEAPON_COMBATPISTOL", ammo = 200},
                    {name = "WEAPON_CARBINERIFLE", ammo = 250},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 100},
                    {name = "WEAPON_SMG", ammo = 250},
                    {name = "WEAPON_SNIPERRIFLE", ammo = 50},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            }
        },
        vehicles = {
            ["Patrouille"] = {
                {label = "Dacia Logan", model = "police"},
                {label = "Peugeot 5008", model = "police2"}
            },
            ["Intervention"] = {
                {label = "Véhicule d'intervention", model = "police3"}
            }
        },
        peds = {
            accueil = {model = "s_f_y_cop_01", coords = vector4(440.953857, -978.883545, 30.678345, 170.078735)},
            armurerie = {model = "s_m_y_cop_01", coords = vector4(454.035156, -979.753845, 30.678345, 85.039368)},
            garage = {model = "s_m_y_cop_01", coords = vector4(441.876923, -1013.696716, 28.622681, 181.417328)}
        },
        uniforms = {
            [0] = { -- Grade 0 - Liste des tenues disponibles
                -- IMPORTANT : Remplacez les valeurs ci-dessous par les vraies valeurs de vos uniformes
                -- Utilisez esx_skin ou skinchanger pour obtenir les bonnes valeurs
                -- Noms basés sur vMenu : mask, arms, pants, bags, shoes, chain, undershirt, armor, decals, jacket, helmet, glasses
                ["Police Secours"] = {
                    male = { 
                        ['undershirt'] = {id = 58, txt = 0}, 
                        ['jacket'] = {id = 55, txt = 0}, 
                        ['pants'] = {id = 24, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}, -- Exemple
                    },
                    female = { 
                        ['undershirt'] = {id = 35, txt = 0}, 
                        ['jacket'] = {id = 48, txt = 0}, 
                        ['pants'] = {id = 34, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}, -- Exemple
                    }
                }
            },
            [1] = { -- Grade 1 - Hérite du grade 0 + ajouts
                ["BMO"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["VTT"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                }
            },
            [2] = { -- Grade 2 - Hérite des grades 0, 1 + ajouts
                ["BAC"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["BAC75N"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
            },
            [3] = { -- Grade 3 - Hérite des grades 0, 1, 2 + ajouts
                ["BRI"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["RAID"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
            }
        },
        -- Actions F6 (agnostic - configurées par job)
        actions = {
            {label = "Menotter", action = "handcuff", icon = "handcuff"},
            {label = "Fouiller", action = "search", icon = "search"},
            {label = "Escorter", action = "escort", icon = "user"},
            {label = "Mettre véhicule", action = "put_in_vehicle", icon = "car"},
            {label = "Sortir véhicule", action = "out_the_vehicle", icon = "car"},
            {label = "Identité", action = "identity_card", icon = "user"},
            {label = "Amende", action = "fine", icon = "briefcase"}
        },
        -- Images des grades (optionnel - chemin relatif depuis web/dist/)
        -- Placez vos images dans web/public/grades/ et elles seront copiées dans web/dist/grades/ lors du build
        -- Format recommandé: PNG, JPG ou SVG (24x24px ou plus, sera redimensionné automatiquement)
        -- Exemple: gradeImages = {[0] = "grades/police_grade_0.png", [1] = "grades/police_grade_1.png"}
        gradeImages = {
            -- [0] = "grades/police_grade_0.png",
            -- [1] = "grades/police_grade_1.png",
            -- [2] = "grades/police_grade_2.png",
            -- [3] = "grades/police_grade_3.png"
        }
    },

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    ['gn'] = {
        label = "Gendarmerie Nationale",
        color = "#262f49",
        accueil = vector3(-3169.0986328125, 1083.4665527344, 20.752283096313),
        vestiaire = vector3(-3161.1806640625, 1053.7764892578, 20.851533889771),
        armurerie = vector3(-3185.2175292969, 1066.4820556641, 20.84818649292),
        garage = {
            spawn = vector4(-3159.6140136719, 1118.2352294922, 20.844816207886, 65.462753295898), -- Point d'interaction
            spawnPoint = vector4(-3160.3842773438, 1110.8365478516, 20.860792160034, 61.498977661133), -- Point de sortie du véhicule
            deletePoint = vector3(-3178.3142089844, 1109.3587646484, 20.860746383667) -- Point de rentrée du véhicule
        },
        weaponPacks = {
            [0] = { -- Grade 0
                ["Gendarme Adjoint Volontaire"] = {
                    {name = "WEAPON_PISTOL", ammo = 100},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [1] = { -- Grade 1
                ["Sous-officiers"] = {
                    {name = "WEAPON_PISTOL", ammo = 100},
                    {name = "WEAPON_CARBINERIFLE", ammo = 150},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [2] = { -- Grade 2
                ["Officiers"] = {
                    {name = "WEAPON_COMBATPISTOL", ammo = 150},
                    {name = "WEAPON_SMG", ammo = 200},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 50},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [3] = { -- Grade 3
                ["PSIG / GIGN"] = {
                    {name = "WEAPON_COMBATPISTOL", ammo = 200},
                    {name = "WEAPON_CARBINERIFLE", ammo = 250},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 100},
                    {name = "WEAPON_SMG", ammo = 250},
                    {name = "WEAPON_SNIPERRIFLE", ammo = 50},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            }
        },
        vehicles = {
            ["[PAM]"] = {
                {label = "Megane 4 Estate", model = "rmegane4estategn"},
                {label = "Peugeot Rifter", model = "riftergn1"},
                {label = " Renault Kangoo", model = "kangoogn"},
                {label = "Peugeot Expert", model = "expertgn"},
                {label = "Peugeot 5008", model = "50082021gn"},
            },
            ["[EDCF]"] = {
                {label = "BMW 1200 RT", model = "bmw1200rtgn"},
                {label = "Alpine A110", model = "ralpinegn"},
                {label = "Megane RS", model = "meganers"},
            },
            ["[PSIG/GIGN]"] = {
                {label = "Renault Talisman Bana", model = "talismanpsig"},
                {label = "Peugeot 308 Bana", model = "3082022gn"},
            },

        },
        peds = {
            accueil = {model = "s_f_y_cop_01", coords = vector4(-3170.0080566406, 1084.0064697266, 20.848173141479, 245.10333251953)},
            garage = {model = "s_m_y_cop_01", coords = vector4(-3159.6140136719, 1118.2352294922, 20.844816207886, 65.462753295898)}
        },
        uniforms = {
            [0] = { -- Grade 0 - Liste des tenues disponibles
                -- IMPORTANT : Remplacez les valeurs ci-dessous par les vraies valeurs de vos uniformes
                -- Utilisez esx_skin ou skinchanger pour obtenir les bonnes valeurs
                -- Noms basés sur vMenu : mask, arms, pants, bags, shoes, chain, undershirt, armor, decals, jacket, helmet, glasses
                ["Gendarme"] = {
                    male = { 
                        ['undershirt'] = {id = 58, txt = 0}, 
                        ['jacket'] = {id = 55, txt = 0}, 
                        ['pants'] = {id = 24, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}, -- Exemple
                    },
                    female = { 
                        ['undershirt'] = {id = 35, txt = 0}, 
                        ['jacket'] = {id = 48, txt = 0}, 
                        ['pants'] = {id = 34, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}, -- Exemple
                    }
                }
            },
            [1] = { -- Grade 1 - Hérite du grade 0 + ajouts
                ["BMO"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["VTT"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                }
            },
            [2] = { -- Grade 2 - Hérite des grades 0, 1 + ajouts
                ["BAC"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["BAC75N"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
            },
            [3] = { -- Grade 3 - Hérite des grades 0, 1, 2 + ajouts
                ["BRI"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["RAID"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
            }
        },
        -- Actions F6 (agnostic - configurées par job)
        actions = {
            {label = "Menotter", action = "handcuff", icon = "handcuff"},
            {label = "Fouiller", action = "search", icon = "search"},
            {label = "Escorter", action = "escort", icon = "user"},
            {label = "Mettre véhicule", action = "put_in_vehicle", icon = "car"},
            {label = "Sortir véhicule", action = "out_the_vehicle", icon = "car"},
            {label = "Identité", action = "identity_card", icon = "user"},
            {label = "Amende", action = "fine", icon = "briefcase"}
        },
        -- Images des grades (optionnel - chemin relatif depuis web/dist/)
        -- Placez vos images dans web/public/grades/ et elles seront copiées dans web/dist/grades/ lors du build
        -- Format recommandé: PNG, JPG ou SVG (24x24px ou plus, sera redimensionné automatiquement)
        -- Exemple: gradeImages = {[0] = "grades/police_grade_0.png", [1] = "grades/police_grade_1.png"}
        gradeImages = {
            [0] = "grades/gendarmerie/gav.png",
            [1] = "grades/gendarmerie/brg.png",
            [2] = "grades/gendarmerie/brgch.png",
            [3] = "grades/gendarmerie/mdl.png",
            [4] = "grades/gendarmerie/mdlc.png",
            [5] = "grades/gendarmerie/mdlch.png",
            [6] = "grades/gendarmerie/adj.png",
            [7] = "grades/gendarmerie/adc.png",
            [8] = "grades/gendarmerie/mjr.png",
            [9] = "grades/gendarmerie/ltn.png",
            [10] = "grades/gendarmerie/cpt.png",
            [11] = "grades/gendarmerie/cdt.png",
            [12] = "grades/gendarmerie/ltncol.png",
            [13] = "grades/gendarmerie/col.png",
            [14] = "grades/gendarmerie/gdb.png",
        }
    },

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    ['samu'] = {
        label = "SAMU",
        color = "#d0ff00",
        accueil = vector3(-435.19979858398, -324.1872253418, 34.91072845459),
        vestiaire = vector3(-438.2294921875, -307.59155273438, 34.91051864624),
        armurerie = vector3(-452.03234863281, -324.81225585938, 34.910736083984),
        garage = {
            spawn = vector3(-510.78506469727, -340.84942626953, 34.385189056396), -- Point d'interaction
            spawnPoint = vector4(-501.16159057617, -335.47659301758, 34.385196685791, 257.05895996094), -- Point de sortie du véhicule
            deletePoint = vector3(-501.16235351562, -335.47579956055, 34.385196685791), -- Point de rentrée du véhicule
        },
        weaponPacks = {
            [0] = { -- Grade 0
                ["Gendarme Adjoint Volontaire"] = {
                    {name = "WEAPON_PISTOL", ammo = 100},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [1] = { -- Grade 1
                ["Sous-officiers"] = {
                    {name = "WEAPON_PISTOL", ammo = 100},
                    {name = "WEAPON_CARBINERIFLE", ammo = 150},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [2] = { -- Grade 2
                ["Officiers"] = {
                    {name = "WEAPON_COMBATPISTOL", ammo = 150},
                    {name = "WEAPON_SMG", ammo = 200},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 50},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            },
            [3] = { -- Grade 3
                ["PSIG / GIGN"] = {
                    {name = "WEAPON_COMBATPISTOL", ammo = 200},
                    {name = "WEAPON_CARBINERIFLE", ammo = 250},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 100},
                    {name = "WEAPON_SMG", ammo = 250},
                    {name = "WEAPON_SNIPERRIFLE", ammo = 50},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_STUNGUN", ammo = 1},
                    {name = "WEAPON_FLASHLIGHT", ammo = 1}
                }
            }
        },
        vehicles = {
            ["Ambulances"] = {
                {label = "[SMUR] Peugeot 3008", model = "3008samu"},
                {label = "[SMUR] Ford Focus", model = "focussamu"},
            },
            ["Véhicules tout-terrain"] = {
                {label = "[SMUR] Ford Ranger 4x4", model = "rangersamu"},
                {label = "[SMUR] Mercedes UMH", model = "umhnecker2"},
            }
        },
        peds = {
            accueil = {model = "s_m_m_doctor_01", coords = vector4(-435.19979858398, -324.1872253418, 34.91072845459, 166.45576477051)},
            garage = {model = "s_m_m_doctor_01", coords = vector4(-510.78506469727, -340.84942626953, 34.385189056396, 265.84228515625)}
        },
        uniforms = {
            [0] = { -- Grade 0 - Liste des tenues disponibles
                -- IMPORTANT : Remplacez les valeurs ci-dessous par les vraies valeurs de vos uniformes
                -- Utilisez esx_skin ou skinchanger pour obtenir les bonnes valeurs
                -- Noms basés sur vMenu : mask, arms, pants, bags, shoes, chain, undershirt, armor, decals, jacket, helmet, glasses
                ["Infirmier"] = {
                    male = { 
                        ['undershirt'] = {id = 58, txt = 0}, 
                        ['jacket'] = {id = 55, txt = 0}, 
                        ['pants'] = {id = 24, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}, -- Exemple
                    },
                    female = { 
                        ['undershirt'] = {id = 35, txt = 0}, 
                        ['jacket'] = {id = 48, txt = 0}, 
                        ['pants'] = {id = 34, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}, -- Exemple
                    }
                }
            },
            [1] = { -- Grade 1 - Hérite du grade 0 + ajouts
                ["BMO"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["VTT"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                }
            },
            [2] = { -- Grade 2 - Hérite des grades 0, 1 + ajouts
                ["BAC"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["BAC75N"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
            },
            [3] = { -- Grade 3 - Hérite des grades 0, 1, 2 + ajouts
                ["BRI"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
                ["RAID"] = {
                    male = { ['undershirt'] = {id = 58, txt = 0}, ['jacket'] = {id = 55, txt = 0}, ['pants'] = {id = 24, txt = 0} },
                    female = { ['undershirt'] = {id = 35, txt = 0}, ['jacket'] = {id = 48, txt = 0}, ['pants'] = {id = 34, txt = 0} }
                },
            }
        },
        -- Actions F6 (agnostic - configurées par job)
        actions = {
            {label = "Menotter", action = "handcuff", icon = "handcuff"},
            {label = "Fouiller", action = "search", icon = "search"},
            {label = "Escorter", action = "escort", icon = "user"},
            {label = "Mettre véhicule", action = "put_in_vehicle", icon = "car"},
            {label = "Sortir véhicule", action = "out_the_vehicle", icon = "car"},
            {label = "Identité", action = "identity_card", icon = "user"},
            {label = "Amende", action = "fine", icon = "briefcase"}
        },
        -- Images des grades (optionnel - chemin relatif depuis web/dist/)
        -- Placez vos images dans web/public/grades/ et elles seront copiées dans web/dist/grades/ lors du build
        -- Format recommandé: PNG, JPG ou SVG (24x24px ou plus, sera redimensionné automatiquement)
        -- Exemple: gradeImages = {[0] = "grades/police_grade_0.png", [1] = "grades/police_grade_1.png"}
        gradeImages = {
            -- [0] = "grades/samu_grade_0.png",
            -- [1] = "grades/samu_grade_1.png",
            -- [2] = "grades/samu_grade_2.png",
            -- [3] = "grades/samu_grade_3.png"
        }
    }
}