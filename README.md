🧠 Context & Vision : TSPD-reworked

Note pour l'IA Développement : Ce document décrit la philosophie de conception et l'expérience utilisateur attendue. Utilise ce contexte pour générer du code cohérent avec la vision "No-Inventory".

🎯 Le Concept Fondamental : "L'Action avant la Gestion"

TSPD-reworked est né d'un besoin de simplification. Sur la plupart des serveurs FiveM, jouer policier est fastidieux : il faut acheter ses menottes, gérer le poids de son inventaire, ne pas perdre son arme, etc.

Ici, nous imaginons l'inverse :
Le script doit agir comme un facilitateur de Roleplay. Le système d'inventaire est totalement contourné. Le joueur est soit "Civil", soit "En Service". S'il est en service, il a droit à ses outils, point final.

🎬 Le Scénario Utilisateur (User Journey)

Voici comment le script doit être "imaginé" et ressenti par le joueur. Le code doit servir ce flux exact :

1. Le Recrutement (L'Engagement)

L'Imaginaire : Le joueur entre dans un commissariat. Il n'est personne. Il s'approche du comptoir d'accueil.

La Mécanique : Pas de commande chat /setjob. Une interaction physique (Marker + Touche E) ouvre une interface immersive.

L'Action : Une belle fenêtre "Recrutement" s'ouvre. Le joueur clique sur "Signer le contrat".

Le Résultat : Il devient instantanément police (Grade 0) dans la base de données. Il fait partie de l'équipe.

2. La Métamorphose (Le Vestiaire)

L'Imaginaire : Le policier arrive en jeans/baskets. Il doit se mettre en tenue pour travailler.

La Mécanique : Il va aux casiers. L'UI s'ouvre. Un gros bouton "PRENDRE LE SERVICE".

Le Résultat :

Le script sauvegarde sa tenue civile en mémoire (pas en item).

Le script applique l'uniforme correspondant à son grade (configuré).

Une variable d'état isOnDuty passe à true. C'est le feu vert pour tout le reste.

3. L'Armement (Le Loadout)

L'Imaginaire : Un policier ne "craft" pas son arme. Il va à l'armurerie et on lui donne son paquetage.

La Mécanique : L'armurerie ne s'ouvre QUE si isOnDuty est vrai.

L'Action : L'UI affiche des "Packs" (ex: Patrouille Standard ou Opération SWAT).

Le Résultat :

Le joueur clique sur un pack.

Le script nettoie ses armes actuelles.

Le script lui GiveWeaponToPed le contenu du pack.

Aucun item n'est ajouté dans l'inventaire SQL. C'est du natif pur.

4. L'Intervention (Le Garage)

L'Imaginaire : Les clés sont sur le contact. On prend la voiture et on part.

La Mécanique : Pas de système de clés compliqué.

L'Action : Le joueur choisit "Véhicule Patrouille". La voiture spawn, le joueur est téléporté dedans.

🏗️ Architecture Modulaire (La Logique de Code)

Pour respecter cette vision, le code doit suivre ces règles strictes :

Agnostique du Job : Le script ne doit pas contenir de code if job == 'police'. Il doit lire une configuration. Si j'ajoute un job "Jardiniers" dans le config avec des tondeuses comme armes, le script doit marcher immédiatement.

State Machine : Le cœur du script est l'état isOnDuty.

isOnDuty = false : Le joueur est un civil, il n'a accès à rien.

isOnDuty = true : Le joueur a accès aux garages, armureries et actions F6.

UI First : Aucune action ne passe par des menus textes moche. Tout passe par l'interface React/Vite pour l'immersion.

Sanitisation : À la déconnexion ou fin de service, tout équipement "donné" par le script doit disparaître. On ne garde pas une arme de service chez soi.

En résumé pour l'IA : Code un système fluide, visuel et permissif pour celui qui travaille, mais restrictif pour celui qui ne l'est pas. Fais disparaître la lourdeur technique (items, poids, shops) au profit de l'expérience de jeu immédiate.