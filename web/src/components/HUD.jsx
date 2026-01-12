import { useState, useEffect } from 'react';

function HUD() {
  const [isVisible, setIsVisible] = useState(true);
  const [playerId, setPlayerId] = useState(undefined);
  const [playerName, setPlayerName] = useState('Nom Prénom');
  const [job, setJob] = useState('Métier');
  const [grade, setGrade] = useState('');
  const [gradeNum, setGradeNum] = useState(0);
  const [gradeImage, setGradeImage] = useState(null);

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
          if (data.job !== undefined) setJob(data.job || 'Sans emploi');
          if (data.grade !== undefined) setGrade(data.grade || '');
          if (data.gradeNum !== undefined) setGradeNum(data.gradeNum);
          if (data.gradeImage !== undefined) {
            const imagePath = data.gradeImage && data.gradeImage.trim() !== '' ? data.gradeImage : null;
            setGradeImage(imagePath);
          }
          break;
        case 'updateAll':
          if (data.playerId !== undefined) setPlayerId(data.playerId);
          if (data.playerName !== undefined) setPlayerName(data.playerName);
          if (data.job !== undefined) setJob(data.job || 'Sans emploi');
          if (data.grade !== undefined) setGrade(data.grade || '');
          if (data.gradeNum !== undefined) setGradeNum(data.gradeNum);
          if (data.gradeImage !== undefined) {
            const imagePath = data.gradeImage && data.gradeImage.trim() !== '' ? data.gradeImage : null;
            console.log('[HUD] Grade image reçu:', imagePath, 'Grade:', data.grade, 'GradeNum:', data.gradeNum);
            setGradeImage(imagePath);
          }
          setIsVisible(data.show !== undefined ? data.show : true);
          break;
      }
    };

    window.addEventListener('message', handleMessage);
    console.log('[HUD React] Écoute des messages activée');

    return () => {
      window.removeEventListener('message', handleMessage);
    };
  }, []);

  return (
    <div id="hud-container" className={isVisible ? '' : 'hidden'}>
      <div className="hud-content">
        <div className="player-info-minimal">
          <div className="player-name-minimal">{playerName}</div>
          {(job !== 'Sans emploi' || gradeImage) && (
            <div className="player-job-minimal">
              <span>{job !== 'Sans emploi' ? job : ''}</span>
              {gradeImage && gradeImage.trim() !== '' && (
                <img 
                  src={gradeImage.startsWith('./') || gradeImage.startsWith('/') ? gradeImage : `./${gradeImage}`} 
                  alt={grade || job}
                  className="grade-image-minimal"
                  onError={(e) => {
                    e.target.style.display = 'none';
                  }}
                />
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

export default HUD;
