Config = {}

-- ============================================
-- CONFIGURATION GÉNÉRALE
-- ============================================
Config.DrawDistance = 3.0 -- Distance d'affichage des interactions (en mètres)
Config.Debug = false -- Active les markers pour voir tous les points configurés (true = visible, false = invisible)
Config.UseOxTarget = false -- Utilise ox_target pour les interactions (si disponible, sinon utilise le système par défaut)

-- Groupes staff qui ont accès à tout (tenues, véhicules, armes) peu importe le grade
Config.StaffGroups = {
    -- Ajoutez ici les groupes staff de votre serveur
    -- Exemple: 'admin', 'superadmin', 'moderator'
}

-- ============================================
-- CONFIGURATION DES NOTIFICATIONS
-- ============================================
Config.Notifications = {
    enabled = true, -- Activer/désactiver les notifications
    gradeChange = true, -- Notifier les changements de grade
    promotion = true, -- Notifier les promotions
    demotion = true, -- Notifier les rétrogradations
    fire = true, -- Notifier les licenciements
    recruit = true, -- Notifier les recrutements
    sound = true, -- Activer les sons pour les notifications
    duration = 5000 -- Durée d'affichage en millisecondes
}

-- ============================================
-- CONFIGURATION DE L'INTERFACE
-- ============================================
Config.UI = {
    theme = "dark", -- "dark" ou "light"
    hudMode = "normal", -- "normal" ou "compact"
    animations = true, -- Activer les animations
    transitionDuration = 300 -- Durée des transitions en millisecondes
}

-- ============================================
-- CONFIGURATION ADMIN
-- ============================================
Config.Admin = {
    enabled = true, -- Activer le menu admin
    command = "jobadmin", -- Commande pour ouvrir le menu admin
    groups = { -- Groupes autorisés à utiliser le menu admin
        "admin",
        "superadmin"
    }
}

-- ============================================
-- CONFIGURATION DES MÉTIERS
-- ============================================
-- 
-- STRUCTURE D'UN MÉTIER (tous les champs sont OBLIGATOIRES sauf mention contraire) :
-- 
--   [jobName] = {
--       -- INFORMATIONS DE BASE (OBLIGATOIRE)
--       label = "Nom du métier",                    -- Nom affiché dans l'interface
--       color = "#1e40af",                          -- Couleur hexadécimale pour l'interface
--       
--       -- SYSTÈME DE RECRUTEMENT ET HIÉRARCHIE (OBLIGATOIRE même pour FreeAccess)
--       whitelisted = false,                        -- true = recrutement sur concours/dossier uniquement, false = recrutement libre
--       recruiterGrade = 1,                         -- Grade minimum pour recruter un joueur
--       bossGrade = 2,                              -- Grade minimum pour gérer les employés (promouvoir, rétrograder, licencier)
--       recruiterPoint = vector3(x, y, z),          -- Point d'interaction pour recruter
--       bossPoint = vector3(x, y, z),               -- Point d'interaction pour la gestion RH
--       
--       -- POINTS D'INTERACTION (OBLIGATOIRE)
--       accueil = vector3(x, y, z),                  -- Point d'accueil (accessible à tous)
--       vestiaire = vector3(x, y, z),                -- Point de vestiaire (accessible aux membres du métier)
--       armurerie = vector3(x, y, z),                -- Point d'armurerie (accessible aux membres du métier)
--       garage = {                                  -- Configuration du garage
--           spawn = vector4(x, y, z, heading),      -- Point d'interaction
--           spawnPoint = vector4(x, y, z, heading), -- Point de sortie du véhicule
--           deletePoint = vector3(x, y, z)          -- Point de rentrée du véhicule
--       },
--       
--       -- CONFIGURATION DES PEDs (NPCs) (OBLIGATOIRE - tous les points doivent être déclarés)
--       peds = {
--           accueil = {
--               enabled = true,                      -- true pour activer le PED, false pour le désactiver
--               model = "s_f_y_cop_01",             -- Modèle du PED
--               coords = vector4(x, y, z, heading)   -- Coordonnées avec orientation
--           },
--           vestiaire = { enabled = false, model = "model", coords = vector4(0, 0, 0, 0) },
--           armurerie = { enabled = false, model = "model", coords = vector4(0, 0, 0, 0) },
--           garage = { enabled = false, model = "model", coords = vector4(0, 0, 0, 0) },
--           recruiterPoint = { enabled = false, model = "model", coords = vector4(0, 0, 0, 0) },
--           bossPoint = { enabled = false, model = "model", coords = vector4(0, 0, 0, 0) }
--       },
--       
--       -- OPTIONNEL (peut être omis si non utilisé)
--       weaponPacks = { [grade] = { ["PackName"] = { {name = "WEAPON_...", ammo = X} } } },
--       vehicles = { ["Catégorie"] = { {label = "Nom", model = "model"} } },
--       uniforms = { [grade] = { ["TenueName"] = { male = {...}, female = {...} } } },
--       gradeImages = { [grade] = "grades/job/grade.png" }
--   }
--

Config.Jobs = {
    ['pn'] = {
        -- Informations de base
        label = "Police Nationale",
        color = "#1e40af",
        
        -- Système de recrutement et hiérarchie 
        whitelisted = false, 
        recruiterGrade = 1, 
        bossGrade = 2, 
        recruiterPoint = vector3(259.85, -1374.73, 30.56), 
        bossPoint = vector3(264.3, -1371.21, 34.04), 
        
        -- Points d'interaction
        accueil = vector3(252.53, -1383.86, 30.56), 
        vestiaire = vector3(251.96, -1388.63, 37.72), 
        armurerie = vector3(266.75, -1371.74, 30.56), 
        garage = {
            spawn = vector4(252.28, -1376.35, 24.71, 145.51), 
            spawnPoint = vector4(233.43, -1376.73, 24.71, 235.8), 
            deletePoint = vector3(247.23, -1406.73, 24.71) 
        },
        weaponPacks = {
            [0] = { -- Grade 0 - Police Secours
                ["Police Secours"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_PISTOL", ammo = 45},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_COMBATPDW", ammo = 60},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_GAZEUSE", ammo = 1},
                    {name = "WEAPON_LBD", ammo = 15}
                }
            },
            [1] = { -- Grade 1 - BMO
                ["BMO"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_PISTOL", ammo = 45},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_COMBATPDW", ammo = 60},
                    {name = "WEAPON_LBD2", ammo = 15},
                    {name = "WEAPON_GAZEUSE", ammo = 1},
                    {name = "WEAPON_VINTAGEPISTOL", ammo = 30}
                }
            },
            [2] = { -- Grade 2 - BAC
                ["BAC"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_COMBATPISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_SMG", ammo = 90},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_GAZEUSE", ammo = 1},
                    {name = "WEAPON_LBD2", ammo = 15},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1}
                }
            },
            [3] = { -- Grade 3 - CRS
                ["CRS"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_PISTOL", ammo = 45},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_HEAVYSHOTGUN", ammo = 24},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_GAZEUSE", ammo = 1},
                    {name = "WEAPON_LGCOUGAR", ammo = 30},
                    {name = "WEAPON_LBD", ammo = 20}
                }
            },
            [4] = { -- Grade 4 - BRI/RAID
                ["BRI/RAID"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_COMBATPISTOL", ammo = 60, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_LBD", ammo = 20},
                    {name = "WEAPON_GAZEUSE", ammo = 1},
                    {name = "WEAPON_CARBINERIFLE", ammo = 120, components = {"COMPONENT_AT_AR_FLSH"}},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 24, components = {"COMPONENT_AT_AR_FLSH"}}
                }
            }
        },
        vehicles = {
            ["[PS] Police Secours"] = {
                {label = "BMW R1200 RT", model = "bmr12pn"},
                {label = "Citroën C4", model = "citpn"},
                {label = "Peugeot 2008", model = "p2026pn"},
                {label = "Peugeot 5008", model = "p5008pn"},
                {label = "Peugeot 5008 (2)", model = "p5008pn2"},
                {label = "Peugeot Expert", model = "pexppn"},
                {label = "Renault Megane", model = "rmegpn"},
                {label = "Ford Focus", model = "ffocpn"},
                {label = "Peugeot 3008", model = "p3008pn"},
                {label = "Peugeot 308", model = "p308pn"},
                {label = "Renault Rifter", model = "rriftpn"},
                {label = "Renault Scenic", model = "rscenpn"},
                {label = "Skoda Kodiaq", model = "skkodpn"},
                {label = "Skoda Octavia", model = "skoctpn"},
            },
            ["[BAC] Brigade Anti-Criminalité"] = {
                {label = "Renault Megane Banalisée", model = "rmegpnban"},
                {label = "Peugeot 308 Banalisée", model = "p308pnban"},
                {label = "Peugeot 508 Banalisée", model = "p508pnban"},
                {label = "Renault Megane 4 Estate Bana", model = "rmeg4epnban"},
                {label = "Renault Megane 4 Bana", model = "rmeg4pnban"},
                {label = "Skoda Octavia Banalisée", model = "skoctpnban"},
                {label = "VW Passat Banalisée", model = "vwpaspnban"},
                {label = "VW Passat Banalisée (2)", model = "vwpaspnban2"},
            },
            ["[BAC75N] BAC Nuit Paris"] = {
                {label = "Ford Mondeo", model = "fmonpn"},
                {label = "Renault Talisman", model = "rtalpn"},
                {label = "Skoda Octavia Banalisée", model = "skoctpnmar"},
                {label = "VW Golf", model = "vwgolfpn"},
            },
            ["[CRS] Compagnies Républicaines"] = {
                {label = "BMW R1200 RT CRS", model = "bmr12pncrs"},
                {label = "BMW R1200 RT CRS (E)", model = "bmr12pncrse"},
                {label = "Peugeot 5008 CRS", model = "p5008pncrs"},
                {label = "Peugeot 5008 CRS (2)", model = "p5008pncrs2"},
                {label = "Renault Megane CRS", model = "rmegpncrs"},
                {label = "Renault Expert CRS", model = "rexppncrs"},
                {label = "Renault Expert CRS MO", model = "rexppncrsmo"},
                {label = "Renault Master CRS", model = "rmaspncrs"},
            },
            ["[BRI] Brigade de Recherche"] = {
                {label = "Ford Transit BRI", model = "ft6pnbri"},
                {label = "PVP BRI", model = "pvppnbri"},
                {label = "Renault Master BRI", model = "rmaspnbri"},
            },
            ["[RAID]"] = {
                {label = "Ford Transit RAID", model = "ft6pnraid"},
                {label = "PVP RAID", model = "pvppnraid"},
                {label = "Renault Expert RAID", model = "rexppnraid"},
            },
            ["[QP] Quartier Prioritaire"] = {
                {label = "Peugeot 5008 QP", model = "p5008pnqp"},
            },
            ["[VTT] Vélo"] = {
                {label = "VTT Police", model = "veloPN"},
            },
        },
        -- Configuration des PEDs (NPCs) pour chaque point
        -- enabled : true pour activer le PED, false pour le désactiver
        -- model : Modèle du PED (ex: "s_f_y_cop_01")
        -- coords : Coordonnées vector4(x, y, z, heading)
        peds = {
            accueil = {
                enabled = true,
                model = "s_f_y_cop_01",
                coords = vector4(253.37, -1384.88, 30.56, 129.75)
            },
            vestiaire = {
                enabled = false, -- Pas de PED pour le vestiaire
                model = "s_m_y_cop_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            armurerie = {
                enabled = true,
                model = "s_m_y_cop_01",
                coords = vector4(267.4, -1372.56, 30.56, 52.39)
            },
            garage = {
                enabled = true,
                model = "s_m_y_cop_01",
                coords = vector4(252.29, -1376.35, 24.71, 145.51)
            },
            recruiterPoint = {
                enabled = false, -- Pas de PED pour le point de recrutement
                model = "s_m_y_cop_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            bossPoint = {
                enabled = false, -- Pas de PED pour le point RH
                model = "s_m_y_cop_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            }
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
        -- Images des grades (optionnel - chemin relatif depuis web/dist/)
        -- Placez vos images dans web/public/grades/ et elles seront copiées dans web/dist/grades/ lors du build
        -- Format recommandé: PNG, JPG ou SVG (24x24px ou plus, sera redimensionné automatiquement)
        -- Exemple: gradeImages = {[0] = "grades/police_grade_0.png", [1] = "grades/police_grade_1.png"}
        gradeImages = {
            [0] = "grades/police/1.egpx.png",
            [1] = "grades/police/2.gpxstg.png",
            [2] = "grades/police/3.gpx.png",
            [3] = "grades/police/4.brgch.png",
            [4] = "grades/police/5.mjr.png",
            [5] = "grades/police/6.ltn.png",
            [6] = "grades/police/7.cpt.png",
            [7] = "grades/police/8.cdt.png",
            [8] = "grades/police/9.com.png",
        }
    },

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    ['gn'] = {
        -- Informations de base
        label = "Gendarmerie Nationale",
        color = "#262f49",
        
        -- Système de recrutement et hiérarchie (OBLIGATOIRE même pour FreeAccess)
        whitelisted = true, -- true = recrutement sur concours/dossier uniquement, false = recrutement libre
        recruiterGrade = 9, -- Grade minimum pour recruter un joueur
        bossGrade = 10, -- Grade minimum pour gérer les employés (promouvoir, rétrograder, licencier)
        recruiterPoint = vector3(-3007.4516601562, 80.348564147949, 11.608128547668), -- Point d'interaction pour recruter
        bossPoint = vector3(-3005.1550292969, 79.429100036621, 11.608504295349), -- Point d'interaction pour la gestion RH
        
        -- Points d'interaction
        accueil = vector3(-3002.4289550781, 77.167877197266, 11.608501434326), -- Point d'accueil (accessible à tous)
        vestiaire = vector3(-2999.9318847656, 75.711051940918, 11.608501434326), -- Point de vestiaire
        armurerie = vector3(-2997.2834472656, 74.360710144043, 11.608501434326), -- Point d'armurerie
        garage = {
            spawn = vector4(-3159.6140136719, 1118.2352294922, 20.844816207886, 65.462753295898), -- Point d'interaction
            spawnPoint = vector4(-3160.3842773438, 1110.8365478516, 20.860792160034, 61.498977661133), -- Point de sortie du véhicule
            deletePoint = vector3(-3178.3142089844, 1109.3587646484, 20.860746383667) -- Point de rentrée du véhicule
        },
        weaponPacks = {
            [0] = { -- Grade 0 - GAV
                ["GAV"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_PISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_COMBATPDW", ammo = 60},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_LBD", ammo = 15}
                }
            },
            [1] = { -- Grade 1 - Sous-officiers
                ["Sous-officiers"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_PISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_SMG", ammo = 90, components = {"COMPONENT_AT_SCOPE_MACRO_02"}},
                    {name = "WEAPON_BULLPUPRIFLE", ammo = 90},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_LBD", ammo = 15}
                }
            },
            [2] = { -- Grade 2 - BMO / OPJ
                ["BMO"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_PISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_GAZEUSE", ammo = 1},
                    {name = "WEAPON_VINTAGEPISTOL", ammo = 30}
                },
                ["OPJ"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_COMBATPISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1}
                }
            },
            [3] = { -- Grade 3 - PSIG / ERI
                ["PSIG"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_COMBATPISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_PUMPSHOTGUN", ammo = 24, components = {"COMPONENT_AT_AR_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_SPECIALCARBINE", ammo = 90, components = {"COMPONENT_AT_AR_FLSH", "COMPONENT_AT_SCOPE_MEDIUM"}},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_LBD", ammo = 20},
                    {name = "WEAPON_GAZEUSE", ammo = 1}
                },
                ["ERI"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_PISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_GAZEUSE", ammo = 1},
                    {name = "WEAPON_LBD", ammo = 20},
                    {name = "WEAPON_SPECIALCARBINE", ammo = 90, components = {"COMPONENT_AT_AR_FLSH"}},
                    {name = "WEAPON_VINTAGEPISTOL", ammo = 30}
                }
            },
            [4] = { -- Grade 4 - GM
                ["GM"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_COMBATPISTOL", ammo = 45, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_SPECIALCARBINE", ammo = 90, components = {"COMPONENT_AT_AR_FLSH"}},
                    {name = "WEAPON_HEAVYSHOTGUN", ammo = 24},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_GAZEUSE2", ammo = 1},
                    {name = "WEAPON_LGCOUGAR", ammo = 30},
                    {name = "WEAPON_LBD", ammo = 20}
                }
            },
            [5] = { -- Grade 5 - GIGN
                ["GIGN"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_COMBATPISTOL", ammo = 60, components = {"COMPONENT_AT_PI_FLSH"}},
                    {name = "WEAPON_STUNGUN", ammo = 3},
                    {name = "WEAPON_CARBINERIFLE", ammo = 120, components = {"COMPONENT_AT_AR_AFGRIP", "COMPONENT_AT_SCOPE_MEDIUM", "COMPONENT_AT_AR_FLSH"}},
                    {name = "WEAPON_PUMPSHOTGUN_MK2", ammo = 24, components = {"COMPONENT_AT_AR_FLSH"}},
                    {name = "WEAPON_SNIPERRIFLE", ammo = 30, components = {"COMPONENT_AT_SCOPE_MAX"}},
                    {name = "WEAPON_LBD", ammo = 20},
                    {name = "WEAPON_NIGHTSTICK", ammo = 1},
                    {name = "WEAPON_FLASHBANG", ammo = 5}
                }
            }
        },
        vehicles = {
            ["[PAM] Patrouille"] = {
                {label = "Peugeot 5008", model = "p5008gnpam"},
                {label = "Renault Expert", model = "rexpgnpam"},
                {label = "Renault Kangoo", model = "rkangnpam"},
                {label = "Renault Megane 3", model = "rmeg3gnpam"},
                {label = "Renault Megane 4 Estate", model = "rmeg4egnpam"},
                {label = "Renault Rifter", model = "rriftgnpam"},
            },
            ["[BMO] Brigade Motorisée"] = {
                {label = "BMW R1200 RT", model = "bmr1200gnbmo"},
                {label = "Yamaha MT-09", model = "ymmt09gnbmo"},
            },
            ["[ERI] Escadron Rapide"] = {
                {label = "Alpine A110", model = "ralpgneri"},
                {label = "Renault Megane RS", model = "rmegrsgneri"},
            },
            ["[PSIG]"] = {
                {label = "Peugeot 308", model = "p308gnpsig"},
                {label = "Renault Talisman", model = "rtalgnpsig"},
            },
            ["[GM] Gendarmerie Mobile"] = {
                {label = "Ford Transit", model = "ft6gngm"},
                {label = "Iveco Daily", model = "ivivgngm"},
                {label = "Peugeot Boxer", model = "pboxgngm"},
                {label = "Renault Master", model = "rmasgngm"},
                {label = "VBRG", model = "vbrggngm"},
            },
            ["[GIGN]"] = {
                {label = "Ford Transit GIGN", model = "ft6gngign"},
            },
            ["[FAGN] Hélicoptères"] = {
                {label = "EC135", model = "abec135gnfag"},
                {label = "EC145", model = "abec145gnfag"},
            },
            ["[FLUVIALE]"] = {
                {label = "Zodiac", model = "zodgnflu"},
            },
            ["[VTT] Vélo"] = {
                {label = "VTT Gendarmerie", model = "velogn"},
            },
        },
        -- Configuration des PEDs (NPCs) pour chaque point
        peds = {
            accueil = {
                enabled = true,
                model = "s_f_y_cop_01",
                coords = vector4(-3170.0080566406, 1084.0064697266, 20.848173141479, 245.10333251953)
            },
            vestiaire = {
                enabled = false,
                model = "s_m_y_cop_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            armurerie = {
                enabled = false,
                model = "s_m_y_cop_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            garage = {
                enabled = true,
                model = "s_m_y_cop_01",
                coords = vector4(-3159.6140136719, 1118.2352294922, 20.844816207886, 65.462753295898)
            },
            recruiterPoint = {
                enabled = false,
                model = "s_m_y_cop_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            bossPoint = {
                enabled = false,
                model = "s_m_y_cop_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            }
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
        -- Images des grades (optionnel - chemin relatif depuis web/dist/)
        -- Placez vos images dans web/public/grades/ et elles seront copiées dans web/dist/grades/ lors du build
        -- Format recommandé: PNG, JPG ou SVG (24x24px ou plus, sera redimensionné automatiquement)
        -- Exemple: gradeImages = {[0] = "grades/police_grade_0.png", [1] = "grades/police_grade_1.png"}
        gradeImages = {
            [0] = "grades/gendarmerie/g2c.png",
            [1] = "grades/gendarmerie/brg.png",
            [2] = "grades/gendarmerie/brgch.png",
            [3] = "grades/gendarmerie/gnd.png",
            [4] = "grades/gendarmerie/mdlc.png",
            [5] = "grades/gendarmerie/mdlch.png",
            [6] = "grades/gendarmerie/adj.png",
            [7] = "grades/gendarmerie/adc.png",
            [8] = "grades/gendarmerie/mjr.png",
            [9] = "grades/gendarmerie/slt.png",
            [10] = "grades/gendarmerie/ltn.png",
            [11] = "grades/gendarmerie/cpt.png",
            [12] = "grades/gendarmerie/cdt.png",
        }
    },

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    ['samu'] = {
        -- Informations de base
        label = "SAMU",
        color = "#d0ff00",
        
        -- Système de recrutement et hiérarchie (OBLIGATOIRE même pour FreeAccess)
        whitelisted = false, -- true = recrutement sur concours/dossier uniquement, false = recrutement libre
        recruiterGrade = 1, -- Grade minimum pour recruter un joueur
        bossGrade = 2, -- Grade minimum pour gérer les employés (promouvoir, rétrograder, licencier)
        recruiterPoint = vector3(-435.19979858398, -324.1872253418, 34.91072845459), -- Point d'interaction pour recruter
        bossPoint = vector3(-435.19979858398, -324.1872253418, 34.91072845459), -- Point d'interaction pour la gestion RH
        
        -- Points d'interaction
        accueil = vector3(-435.19979858398, -324.1872253418, 34.91072845459), -- Point d'accueil (accessible à tous)
        vestiaire = vector3(-438.2294921875, -307.59155273438, 34.91051864624), -- Point de vestiaire
        armurerie = vector3(-452.03234863281, -324.81225585938, 34.910736083984), -- Point d'armurerie
        garage = {
            spawn = vector3(-510.78506469727, -340.84942626953, 34.385189056396), -- Point d'interaction
            spawnPoint = vector4(-501.16159057617, -335.47659301758, 34.385196685791, 257.05895996094), -- Point de sortie du véhicule
            deletePoint = vector3(-501.16235351562, -335.47579956055, 34.385196685791), -- Point de rentrée du véhicule
        },
        weaponPacks = {
            [0] = { -- Grade 0 - Ambulancier
                ["Ambulancier"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1}
                }
            },
            [1] = { -- Grade 1 - Infirmier
                ["Infirmier"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1}
                }
            },
            [2] = { -- Grade 2 - Médecin urgentiste
                ["Médecin"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1}
                }
            }
        },
        vehicles = {
            ["[SMUR] Véhicules Légers"] = {
                {label = "Skoda Kodiaq SMUR", model = "skkodsmusmur"},
                {label = "Skoda Kodiaq SAMU 75", model = "skkodsmu75"},
            },
            ["[SAMU] Mercedes Sprinter"] = {
                {label = "Sprinter SAMU 75", model = "msprsmu75"},
                {label = "Sprinter SAMU 92", model = "msprsmu92"},
                {label = "Sprinter SAMU 94", model = "msprsmu94"},
            },
            ["[DIR] Direction Routes"] = {
                {label = "Renault Master DIR AR", model = "rmasdirar"},
                {label = "Renault Master DIR AR (2)", model = "rmasdirar2"},
                {label = "Renault Master DIR IN", model = "rmasdirin"},
                {label = "Renault Master DIR IN (2)", model = "rmasdirin2"},
            },
            ["[HELICO] Hélicoptère"] = {
                {label = "EC135 SAMU", model = "abec135smu"},
            },
        },
        -- Configuration des PEDs (NPCs) pour chaque point
        peds = {
            accueil = {
                enabled = true,
                model = "s_m_m_doctor_01",
                coords = vector4(-435.19979858398, -324.1872253418, 34.91072845459, 166.45576477051)
            },
            vestiaire = {
                enabled = false,
                model = "s_m_m_doctor_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            armurerie = {
                enabled = false,
                model = "s_m_m_doctor_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            garage = {
                enabled = true,
                model = "s_m_m_doctor_01",
                coords = vector4(-510.78506469727, -340.84942626953, 34.385189056396, 265.84228515625)
            },
            recruiterPoint = {
                enabled = false,
                model = "s_m_m_doctor_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            bossPoint = {
                enabled = false,
                model = "s_m_m_doctor_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            }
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
    },

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    ['sp'] = {
        -- Informations de base
        label = "BSPP",
        color = "#ff4444",
        
        -- Système de recrutement et hiérarchie (OBLIGATOIRE même pour FreeAccess)
        whitelisted = false, -- true = recrutement sur concours/dossier uniquement, false = recrutement libre
        recruiterGrade = 1, -- Grade minimum pour recruter un joueur
        bossGrade = 2, -- Grade minimum pour gérer les employés (promouvoir, rétrograder, licencier)
        recruiterPoint = vector3(-322.98, -1257.03, 31.3), -- Point d'interaction pour recruter
        bossPoint = vector3(-315.53, -1380.01, 34.86), -- Point d'interaction pour la gestion RH
        
        -- Points d'interaction
        accueil = vector3(-312.95, -1370.41, 31.31), -- Point d'accueil (accessible à tous)
        vestiaire = vector3(-319.06, -1371.67, 31.31), -- Point de vestiaire
        armurerie = vector3(-333.64, -1372.03, 31.31), -- Point d'armurerie
        garage = {
            spawn = vector3(-329.39, -1367.03, 31.31),
            spawnPoint = vector4(-318.78, -1357.93, 31.31, 250.0),
            deletePoint = vector3(-342.75, -1358.58, 31.3),
        },
        weaponPacks = {
            [0] = { -- Grade 0 - Sapeur
                ["Sapeur"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_HATCHET", ammo = 1}
                }
            },
            [1] = { -- Grade 1 - Caporal
                ["Caporal"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_HATCHET", ammo = 1},
                    {name = "WEAPON_CROWBAR", ammo = 1}
                }
            },
            [2] = { -- Grade 2 - Sergent
                ["Sergent"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_HATCHET", ammo = 1},
                    {name = "WEAPON_CROWBAR", ammo = 1}
                }
            },
            [3] = { -- Grade 3 - Officier
                ["Officier"] = {
                    {name = "WEAPON_FLASHLIGHT", ammo = 1},
                    {name = "WEAPON_FIREEXTINGUISHER", ammo = 1},
                    {name = "WEAPON_HATCHET", ammo = 1}
                }
            }
        },
        vehicles = {
            ["[VSAV] Ambulances"] = {
                {label = "VSAV", model = "vsavsp3"},
                {label = "VSAV Liberté", model = "vsavsplib"},
                {label = "VSAV Cube", model = "vsavcubesp"},
                {label = "Ambulance Lodgy", model = "dlodspamb"},
            },
            ["[FPT] Fourgon Pompe"] = {
                {label = "FPT", model = "fptsp"},
                {label = "FPT LD", model = "fptspld"},
            },
            ["[CCF] Feux de Forêt"] = {
                {label = "CCF", model = "ccfsp"},
                {label = "CCFL", model = "ccflsp"},
            },
            ["[VL] Véhicules Légers"] = {
                {label = "VLCG", model = "vlcgsp"},
                {label = "VLM", model = "vlmsp"},
                {label = "Kangoo VLCG", model = "rkanspvlcg"},
                {label = "Duster", model = "ddustsp"},
            },
            ["[ENGINS] Engins Spéciaux"] = {
                {label = "EPA (Echelle)", model = "epansp"},
                {label = "FA (Fourgon Auto)", model = "fasp"},
                {label = "FSR", model = "fsrsp"},
                {label = "BUS SP", model = "bussp"},
                {label = "PS", model = "pssp"},
                {label = "VPC", model = "vpcsp"},
                {label = "VPS", model = "vpssp"},
                {label = "VSM", model = "vsmsp"},
                {label = "VTU", model = "vtusp2"},
                {label = "Véhicule Grimp", model = "vgrimpsp3"},
            },
        },
        -- Configuration des PEDs (NPCs) pour chaque point
        peds = {
            accueil = {
                enabled = true,
                model = "s_m_y_fireman_01",
                coords = vector4(-312.95, -1370.41, 31.31, 280.89)
            },
            vestiaire = {
                enabled = false,
                model = "s_m_y_fireman_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            armurerie = {
                enabled = false,
                model = "s_m_y_fireman_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)

            },
            garage = {
                enabled = true,
                model = "s_m_y_fireman_01",
                coords = vector4(-329.28, -1366.76, 31.31, 14.76)
            },
            recruiterPoint = {
                enabled = false,
                model = "s_m_y_fireman_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            },
            bossPoint = {
                enabled = false,
                model = "s_m_y_fireman_01",
                coords = vector4(0.0, 0.0, 0.0, 0.0)
            }
        },
        uniforms = {
            [0] = {
                ["Sapeur"] = {
                    male = {
                        ['undershirt'] = {id = 58, txt = 0},
                        ['jacket'] = {id = 55, txt = 0},
                        ['pants'] = {id = 24, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}
                    },
                    female = {
                        ['undershirt'] = {id = 35, txt = 0},
                        ['jacket'] = {id = 48, txt = 0},
                        ['pants'] = {id = 34, txt = 0},
                        ['shoes'] = {id = 25, txt = 0}
                    }
                }
            }
        },
        gradeImages = {}
    }
}