import { useState, useEffect } from 'react';

function HUD() {
  const [isVisible, setIsVisible] = useState(true);
  const [playerId, setPlayerId] = useState(undefined);
  const [playerName, setPlayerName] = useState('Nom Prénom');
  const [job, setJob] = useState('Métier');
  const [grade, setGrade] = useState('');
  const [gradeNum, setGradeNum] = useState(0);
  const [gradeImage, setGradeImage] = useState(null);
  const [previousJob, setPreviousJob] = useState(null); // Pour détecter le changement de job
  const [hudMode, setHudMode] = useState('normal'); // 'normal' ou 'compact'
  const [theme, setTheme] = useState('dark'); // 'dark' ou 'light'

  useEffect(() => {
    const handleMessage = (event) => {
      const data = event.data;
      
      // Ignorer les messages qui n'ont pas de type (messages du menu radial, etc.)
      if (!data || !data.type) {
        return;
      }

      switch (data.type) {
        case 'show':
          setIsVisible(true);
          break;
        case 'hide':
          setIsVisible(false);
          break;
        case 'update':
          if (data.playerId !== undefined) setPlayerId(data.playerId);
          if (data.playerName !== undefined) setPlayerName(data.playerName);
          if (data.job !== undefined) {
            const newJob = data.job || 'Sans emploi';
            // Si le job a changé, réinitialiser l'image
            if (previousJob !== null && previousJob !== newJob) {
              console.log('[HUD] Job changé de', previousJob, 'vers', newJob, '- Réinitialisation de l\'image');
              setGradeImage(null);
            }
            setJob(newJob);
            setPreviousJob(newJob);
          }
          if (data.grade !== undefined) setGrade(data.grade || '');
          if (data.gradeNum !== undefined) setGradeNum(data.gradeNum);
          // Toujours mettre à jour gradeImage - si la propriété existe (même si null/undefined) ou si elle n'existe pas, réinitialiser
          // Si gradeImage n'est pas dans data, cela signifie qu'il n'y a pas d'image (nil en Lua = propriété absente)
          if (data.hasOwnProperty('gradeImage')) {
            const imagePath = data.gradeImage && typeof data.gradeImage === 'string' && data.gradeImage.trim() !== '' ? data.gradeImage : null;
            setGradeImage(imagePath);
          } else {
            // Si gradeImage n'est pas présent, c'est qu'il n'y a pas d'image (nil en Lua)
            setGradeImage(null);
          }
          break;
        case 'updateAll':
          if (data.playerId !== undefined) setPlayerId(data.playerId);
          if (data.playerName !== undefined) setPlayerName(data.playerName);
          if (data.job !== undefined) {
            const newJob = data.job || 'Sans emploi';
            // Si le job a changé, réinitialiser l'image
            if (previousJob !== null && previousJob !== newJob) {
              console.log('[HUD] Job changé de', previousJob, 'vers', newJob, '- Réinitialisation de l\'image');
              setGradeImage(null);
            }
            setJob(newJob);
            setPreviousJob(newJob);
          }
          if (data.grade !== undefined) setGrade(data.grade || '');
          if (data.gradeNum !== undefined) setGradeNum(data.gradeNum);
          // Toujours mettre à jour gradeImage - si la propriété existe (même si null/undefined) ou si elle n'existe pas, réinitialiser
          // Si gradeImage n'est pas dans data, cela signifie qu'il n'y a pas d'image (nil en Lua = propriété absente)
          if (data.hasOwnProperty('gradeImage')) {
            const imagePath = data.gradeImage && typeof data.gradeImage === 'string' && data.gradeImage.trim() !== '' ? data.gradeImage : null;
            console.log('[HUD] Grade image reçu:', imagePath, 'Grade:', data.grade, 'GradeNum:', data.gradeNum, 'Job:', data.job);
            setGradeImage(imagePath);
          } else {
            // Si gradeImage n'est pas présent, c'est qu'il n'y a pas d'image (nil en Lua)
            console.log('[HUD] Grade image non présent (nil) - Réinitialisation pour Job:', data.job);
            setGradeImage(null);
          }
          if (data.hudMode !== undefined) setHudMode(data.hudMode);
          if (data.theme !== undefined) setTheme(data.theme);
          setIsVisible(data.show !== undefined ? data.show : true);
          break;
        case 'updateTheme':
          if (data.theme !== undefined) setTheme(data.theme);
          if (data.hudMode !== undefined) setHudMode(data.hudMode);
          break;
      }
    };

    window.addEventListener('message', handleMessage);
    console.log('[HUD React] Écoute des messages activée');

    return () => {
      window.removeEventListener('message', handleMessage);
    };
  }, []);

  const hudClass = hudMode === 'compact' ? 'hud-compact' : 'hud-normal';
  const themeClass = theme === 'light' ? 'theme-light' : 'theme-dark';

  return (
    <div id="hud-container" className={`${isVisible ? '' : 'hidden'} ${hudClass} ${themeClass}`}>
      <div className="hud-content">
        <div className="player-info-minimal">
          {hudMode === 'normal' && (
            <div className="player-name-minimal">{playerName}</div>
          )}
          {(job !== 'Sans emploi' || gradeImage) && (
            <div className="player-job-minimal">
              {hudMode === 'normal' && <span>{job !== 'Sans emploi' ? job : ''}</span>}
              {gradeImage && gradeImage.trim() !== '' && (
                <img 
                  src={gradeImage.startsWith('./') || gradeImage.startsWith('/') ? gradeImage : `./${gradeImage}`} 
                  alt={grade || job}
                  className={`grade-image-minimal ${hudMode === 'compact' ? 'compact' : ''}`}
                  onError={(e) => {
                    e.target.style.display = 'none';
                  }}
                />
              )}
              {hudMode === 'compact' && job !== 'Sans emploi' && (
                <span className="text-xs ml-1">{job}</span>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

export default HUD;
