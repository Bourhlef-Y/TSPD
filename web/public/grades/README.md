# Images de Grades

Ce dossier contient les images des grades qui seront affichées dans le HUD à côté du nom du grade.

## Instructions

1. **Placez vos images** dans ce dossier (`web/public/grades/`)
   - Formats supportés: PNG, JPG, SVG
   - Taille recommandée: 24x24px minimum (sera redimensionné automatiquement)
   - Nommez vos fichiers comme vous le souhaitez (ex: `police_grade_0.png`, `gn_grade_1.png`)
   - Vous pouvez organiser vos images dans des sous-dossiers (ex: `grades/gendarmerie/gav.png`)

2. **Configurez dans `config.lua`**
   - Ajoutez le champ `gradeImages` dans la configuration de chaque job
   - Utilisez le numéro de grade comme clé et le chemin relatif depuis `web/dist/` comme valeur
   - Exemples:
   ```lua
   -- Images directement dans grades/
   gradeImages = {
       [0] = "grades/police_grade_0.png",
       [1] = "grades/police_grade_1.png"
   }
   
   -- Images dans un sous-dossier
   gradeImages = {
       [0] = "grades/gendarmerie/gav.png",
       [1] = "grades/gendarmerie/brg.png"
   }
   ```

3. **Build le projet web**
   - Les images dans `web/public/` seront automatiquement copiées dans `web/dist/` lors du build
   - Exécutez `npm run build` dans le dossier `web/`

## Notes

- Les images sont optionnelles : si aucune image n'est configurée pour un grade, seul le texte sera affiché
- Si une image ne peut pas être chargée, elle sera masquée automatiquement
- Les images sont affichées à côté du nom du grade dans le HUD
