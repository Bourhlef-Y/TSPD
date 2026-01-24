import React, { useState, useEffect, useMemo } from 'react';
import { Shield, X, Check, User, Briefcase, Car, LogOut, UserX, Lock, Users, ArrowRightCircle, ArrowLeftCircle, UserPlus, Building2, ArrowUp, ArrowDown, Trash2, Search, Settings, BarChart3 } from 'lucide-react';
import HUD from './components/HUD';

// Fonction helper pour GetParentResourceName (FiveM NUI)
const GetParentResourceName = () => {
  if (window.GetParentResourceName) {
    return window.GetParentResourceName();
  }
  // Fallback si la fonction n'est pas disponible
  return 'TSPD';
};

function App() {
  const [visible, setVisible] = useState(false);
  const [menuType, setMenuType] = useState(null);
  const [data, setData] = useState({});
  const [isMenuClosing, setIsMenuClosing] = useState(false);
  // État pour le texte flottant 3D (World to Screen)
  const [floatingText, setFloatingText] = useState({ x: 0, y: 0, text: '', visible: false });
  // État pour la catégorie de véhicule sélectionnée
  const [selectedCategory, setSelectedCategory] = useState(null);
  // État pour les animations de changement de grade
  const [gradeAnimations, setGradeAnimations] = useState({});
  // État pour la recherche dans le menu RH
  const [searchQuery, setSearchQuery] = useState('');
  // État pour le thème (dark/light)
  const [theme, setTheme] = useState('dark');
  // État pour le mode HUD (normal/compact)
  const [hudMode, setHudMode] = useState('normal');

  const post = React.useCallback((endpoint, body = {}) => {
    fetch(`https://${GetParentResourceName()}/${endpoint}`, {
      method: 'POST',
      body: JSON.stringify(body)
    });
    
    // Ne JAMAIS fermer le menu admin, même pour les autres endpoints
    // Ne pas fermer le menu pour les actions RH (promoteEmployee, demoteEmployee, fireEmployee) et admin
    if (endpoint !== 'promoteEmployee' && endpoint !== 'demoteEmployee' && endpoint !== 'fireEmployee' && endpoint !== 'adminGetJobStats' && endpoint !== 'updateTheme') {
      // Utiliser setMenuType avec callback pour obtenir la valeur actuelle (évite le problème de closure)
      setMenuType(currentMenuType => {
        console.log('[ADMIN MENU] post: vérification fermeture. endpoint:', endpoint, 'currentMenuType:', currentMenuType);
        if (currentMenuType !== 'admin') {
          // Fermeture du menu normal avec animation (sauf si c'est le menu admin)
          setIsMenuClosing(true);
          setTimeout(() => {
              setVisible(false);
              setIsMenuClosing(false);
          }, 200);
        } else {
          console.log('[ADMIN MENU] Fermeture bloquée dans post (menu admin)');
        }
        return currentMenuType; // Ne pas changer le menuType
      });
    }
  }, []);

  useEffect(() => {
    const handleMessage = (event) => {
      // Log tous les messages reçus pour debug (sauf ceux qui spamment)
      if (event.data && event.data.action && event.data.action !== 'updateFloatingText' && event.data.action !== 'hideFloatingText') {
        console.log('[ADMIN MENU] Message reçu:', event.data.action, 'menuType actuel:', menuType, 'visible:', visible);
      }
      
      if (event.data.action === "openMenu") {
        console.log('[ADMIN MENU] Action openMenu reçue. Type:', event.data.type);
        console.log('[ADMIN MENU] Données complètes reçues:', JSON.stringify(event.data.data, null, 2));
        // Réinitialiser l'état de fermeture avant d'ouvrir
        setIsMenuClosing(false);
        setMenuType(event.data.type);
        // Pour le menu admin, s'assurer que les données sont bien préservées
        const newData = event.data.data || {};
        if (event.data.type === 'admin') {
          console.log('[ADMIN MENU] Données admin à sauvegarder:', JSON.stringify(newData, null, 2));
        }
        setData(newData);
        setVisible(true);
        console.log('[ADMIN MENU] État mis à jour: visible=true, menuType=', event.data.type);
        // Réinitialiser la recherche quand on ouvre le menu RH
        if (event.data.type === 'rh') {
          setSearchQuery('');
        }
        // Réinitialiser la catégorie sélectionnée quand on ouvre le menu garage
        if (event.data.type === 'garage') {
          setSelectedCategory(null);
        }
        // Réinitialiser la recherche quand on ouvre le menu admin
        if (event.data.type === 'admin') {
          console.log('[ADMIN MENU] Ouverture du menu admin');
          console.log('[ADMIN MENU] Données reçues:', event.data.data);
          console.log('[ADMIN MENU] Type de données:', typeof event.data.data);
          console.log('[ADMIN MENU] Stats présentes:', event.data.data?.stats ? 'Oui' : 'Non');
          console.log('[ADMIN MENU] Jobs présents:', event.data.data?.jobs ? 'Oui' : 'Non');
          if (event.data.data?.stats) {
            console.log('[ADMIN MENU] Nombre de stats:', Object.keys(event.data.data.stats).length);
            console.log('[ADMIN MENU] Stats complètes:', JSON.stringify(event.data.data.stats, null, 2));
          }
          if (event.data.data?.jobs) {
            console.log('[ADMIN MENU] Nombre de jobs:', Object.keys(event.data.data.jobs).length);
            console.log('[ADMIN MENU] Jobs complets:', JSON.stringify(event.data.data.jobs, null, 2));
          }
          setSearchQuery('');
        }
      } else if (event.data.action === "updateEmployees") {
        // Mettre à jour uniquement les employés sans fermer/rouvrir le menu
        // Ne pas toucher aux données si c'est le menu admin
        if (menuType === 'rh') {
          setData(prevData => {
            console.log('[ADMIN MENU] updateEmployees - prevData:', prevData);
            // Protection: ne pas modifier si c'est le menu admin
            if (menuType === 'admin') {
              console.log('[ADMIN MENU] updateEmployees bloqué pour menu admin');
              return prevData;
            }
            
            const prevEmployees = prevData.employees || [];
            const newEmployees = event.data.employees || [];
            const animations = {};
            
            // Détecter les changements de grade pour chaque employé
            if (prevEmployees.length > 0 && newEmployees.length > 0) {
              newEmployees.forEach(newEmp => {
                // Comparer les IDs en les convertissant en nombres pour éviter les problèmes de type
                const prevEmp = prevEmployees.find(emp => Number(emp.id) === Number(newEmp.id));
                if (prevEmp) {
                  // Vérifier si le grade a changé
                  const prevGrade = Number(prevEmp.grade);
                  const newGrade = Number(newEmp.grade);
                  if (prevGrade !== newGrade) {
                    // Grade a changé - détecter si c'est une promotion ou rétrogradation
                    const direction = newGrade > prevGrade ? 'up' : 'down';
                    animations[newEmp.id] = direction;
                    
                    // Faire disparaître l'animation après 2 secondes
                    setTimeout(() => {
                      setGradeAnimations(prev => {
                        const updated = { ...prev };
                        delete updated[newEmp.id];
                        return updated;
                      });
                    }, 2000);
                  }
                }
              });
            }
            
            // Mettre à jour les animations immédiatement
            if (Object.keys(animations).length > 0) {
              setGradeAnimations(prev => {
                // Fusionner avec les anciennes animations
                const merged = { ...prev, ...animations };
                return merged;
              });
            }
            
            // Retourner les nouvelles données immédiatement
            return {
              ...prevData,
              employees: newEmployees,
              jobName: event.data.jobName,
              label: event.data.label,
              color: event.data.color
            };
          });
        }
      } else if (event.data.action === "checkMenuType") {
        // Répondre au client pour savoir si on peut fermer le menu
        console.log('[ADMIN MENU] checkMenuType reçu. menuType actuel:', menuType);
        if (menuType !== 'admin') {
          // Si ce n'est pas le menu admin, on peut fermer
          console.log('[ADMIN MENU] Fermeture autorisée (menuType:', menuType, ')');
          fetch(`https://${GetParentResourceName()}/closeMenu`, { method: 'POST' });
        } else {
          console.log('[ADMIN MENU] ESC pressé mais menu admin - ne pas fermer');
        }
      } else if (event.data.action === "hideUI" || event.data.action === "closeMenu") {
        console.log('[ADMIN MENU] Fermeture du menu demandée. Action:', event.data.action);
        console.log('[ADMIN MENU] menuType actuel:', menuType);
        console.log('[ADMIN MENU] visible actuel:', visible);
        
        // Ne pas fermer le menu admin automatiquement
        if (menuType === 'admin') {
          console.log('[ADMIN MENU] Tentative de fermeture du menu admin bloquée');
          return;
        }
        
        setIsMenuClosing(true);
        setTimeout(() => {
            setVisible(false);
            setIsMenuClosing(false);
            // Ne pas vider les données si c'est le menu admin (protection)
            setMenuType(currentMenuType => {
              if (currentMenuType !== 'admin') {
                setData({});
                return null;
              }
              return currentMenuType; // Garder le menuType admin
            });
        }, 200);
      } else if (event.data.action === "updateFloatingText") {
        setFloatingText({ x: event.data.x, y: event.data.y, text: event.data.text, visible: true });
      } else if (event.data.action === "hideFloatingText") {
        setFloatingText(prev => ({ ...prev, visible: false }));
      }
    };
    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, [menuType, visible]);

  const closeUI = () => {
    setIsMenuClosing(true);
    fetch(`https://${GetParentResourceName()}/closeMenu`, { method: 'POST' });
    setTimeout(() => {
        setVisible(false);
        setIsMenuClosing(false);
    }, 200);
  };

  const accentColor = data.color || '#3b82f6';
  
  // Mémoriser les stats admin pour éviter les re-renders inutiles
  const adminStats = useMemo(() => {
    if (menuType === 'admin' && data.stats) {
      console.log('[ADMIN MENU] useMemo - stats mémorisés:', Object.keys(data.stats).length, 'jobs');
      return data.stats;
    }
    return null;
  }, [menuType, data.stats]);

  // Fonction pour formater le texte FiveM (couleurs, etc.)
  const formatFiveMText = (text) => {
    if (!text) return { __html: '' };
    let formatted = text
      // Remplacement de INPUT_CONTEXT par une petite keycap E intégrée au texte
      .replace(/~INPUT_CONTEXT~/g, '<span class="inline-flex items-center justify-center bg-white text-black rounded-sm px-1.5 h-5 min-w-[20px] text-xs font-black mx-1 align-middle shadow-sm transform -translate-y-[1px]">E</span>')
      .replace(/~b~/g, '<span class="text-blue-400 font-bold">')
      .replace(/~g~/g, '<span class="text-green-400 font-bold">')
      .replace(/~r~/g, '<span class="text-red-400 font-bold">')
      .replace(/~y~/g, '<span class="text-yellow-400 font-bold">')
      .replace(/~o~/g, '<span class="text-orange-400 font-bold">')
      .replace(/~s~/g, '</span>');
    return { __html: formatted };
  };

  // Le HUD s'affiche toujours
  return (
    <>
      <HUD />

      {/* Texte flottant 3D (World to Screen) */}
      {floatingText.visible && !visible && (
        <div 
            className="fixed z-40 pointer-events-none transform -translate-x-1/2 -translate-y-1/2"
            style={{ 
                left: `${floatingText.x * 100}%`, 
                top: `${floatingText.y * 100}%` 
            }}
        >
            <div className="flex items-center gap-3">
                 <div className="bg-white text-black rounded text-[10px] w-5 h-5 flex items-center justify-center font-black shadow-sm shadow-black/50">E</div>
                 <span 
                    className="text-white text-sm font-bold uppercase tracking-wide whitespace-nowrap" 
                    style={{ textShadow: '0 1px 3px rgba(0,0,0,0.9), 0 0 10px rgba(0,0,0,0.7)' }}
                    dangerouslySetInnerHTML={formatFiveMText(floatingText.text)}
                 ></span>
            </div>
        </div>
      )}
    
      {/* Menu normal */}
      {(visible || isMenuClosing) && (() => {
        // Protection supplémentaire pour le menu admin
        if (menuType === 'admin' && !visible && !isMenuClosing) {
          console.log('[ADMIN MENU] ERREUR: Menu admin devrait être visible mais ne l\'est pas!');
        }
        return true;
      })() && (
        // WRAPPER PLEIN ÉCRAN POUR CENTRER
        <div className={`fixed inset-0 z-50 flex items-center justify-center bg-black/20 transition-opacity duration-300 ${isMenuClosing ? 'opacity-0' : 'opacity-100'}`}>
      
      {/* LA CARTE DU MENU */}
      <div className={`relative w-[500px] overflow-hidden rounded-xl bg-zinc-900 shadow-2xl border border-white/10 transform transition-all ${isMenuClosing ? 'animate-menu-exit' : 'animate-menu-enter'}`}>
        
        {/* En-tête coloré */}
        <div className="relative h-24 w-full overflow-hidden">
          <div className="absolute inset-0 bg-gradient-to-r from-zinc-800 to-zinc-900"></div>
          <div 
            className="absolute bottom-0 left-0 h-1 w-full" 
            style={{ backgroundColor: accentColor, boxShadow: `0 0 20px ${accentColor}` }}
          ></div>
          
          <div className="absolute bottom-4 left-6 flex items-center gap-3">
             <div className="p-2 rounded-lg bg-zinc-800 border border-white/5 shadow-inner">
                {menuType === 'accueil' && <User className="text-white" size={24} />}
                {menuType === 'vestiaire' && <Shield className="text-white" size={24} />}
                {menuType === 'garage' && <Car className="text-white" size={24} />}
                {menuType === 'armurerie' && <Briefcase className="text-white" size={24} />}
                {menuType === 'interaction' && <Shield className="text-white" size={24} />}
                {menuType === 'rh' && <Building2 className="text-white" size={24} />}
                {menuType === 'admin' && <Settings className="text-white" size={24} />}
             </div>
             <div className="flex-1">
               <h3 className="text-xs font-bold uppercase tracking-widest text-zinc-400">{data.label}</h3>
               <h1 className="text-2xl font-black italic text-white tracking-tighter uppercase">
                 {menuType === 'accueil' ? "Recrutement" : menuType === 'interaction' ? "Actions" : menuType === 'rh' ? "Gestion RH" : menuType === 'admin' ? "Administration" : menuType}
               </h1>
             </div>
          </div>

          <button onClick={closeUI} className="absolute top-4 right-4 p-1 text-zinc-500 hover:text-white transition">
            <X size={20} />
          </button>
        </div>

        {/* Contenu */}
        <div className="p-6 space-y-4">
          
          {/* ACCUEIL */}
          {menuType === 'accueil' && (
            <div className="space-y-4">
              {data.hasJob ? (
                // Si le joueur a déjà le job, proposer de retourner en civil
                <>
                  <div className="text-center py-4">
                    <p className="text-zinc-400 mb-6 text-sm">
                      Vous êtes actuellement membre de la <span className="text-white font-bold">{data.label}</span>.
                    </p>
                  </div>
                  <div className="pt-4 border-t border-white/10">
                    <button 
                      onClick={() => post('confirmCivil')}
                      className="w-full py-4 rounded-lg bg-zinc-800 hover:bg-zinc-700 text-white font-bold text-lg shadow-lg transition transform active:scale-95 flex items-center justify-center gap-3"
                    >
                      <UserX size={20}/>
                      <span>RETOURNER EN CIVIL</span>
                    </button>
                    <p className="text-xs text-zinc-500 text-center mt-2">
                      Vous récupérerez votre tenue de base, perdrez vos armes et quitterez ce métier
                    </p>
                  </div>
                </>
              ) : (
                // Si le joueur n'a pas le job
                <div className="text-center py-4">
                  {data.whitelisted ? (
                    // Si whitelisted, afficher un message de recrutement sur concours/dossier
                    <>
                      <div className="mb-4 p-4 rounded-lg bg-zinc-800/50 border border-yellow-500/30">
                        <Lock className="mx-auto mb-2 text-yellow-500" size={32} />
                        <p className="text-yellow-400 font-bold mb-2">Recrutement sur concours / dossier</p>
                        <p className="text-zinc-400 text-sm">
                          Ce métier nécessite un recrutement spécifique. Contactez un recruteur ou un membre de la hiérarchie pour postuler.
                        </p>
                      </div>
                    </>
                  ) : (
                    // Si non whitelisted, proposer de rejoindre le service
                    <>
                      <p className="text-zinc-400 mb-6 text-sm">
                        Rejoignez les rangs officiels de la <span className="text-white font-bold">{data.label}</span>.
                      </p>
                      <button 
                        onClick={() => post('confirmJob', { job: data.job })}
                        className="w-full py-4 rounded-lg bg-white hover:bg-zinc-200 text-black font-black uppercase tracking-wider transition transform active:scale-95 flex items-center justify-center gap-2"
                      >
                        <span>Devenir {data.label}</span>
                        <Check size={18} strokeWidth={3} />
                      </button>
                    </>
                  )}
                </div>
              )}
            </div>
          )}

          {/* VESTIAIRE */}
          {menuType === 'vestiaire' && (
            <div className="flex flex-col gap-2 max-h-[500px] overflow-y-auto pr-2 custom-scrollbar">
              {data.uniforms && data.uniforms.map((uniform, index) => (
                <button
                  key={index}
                  onClick={() => post('putUniform', { uniformName: uniform.name, jobName: data.jobName })}
                  className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group animate-list-item"
                  style={{ animationDelay: `${index * 50}ms` }}
                >
                  <div className="flex items-center gap-3">
                    <Shield size={20} className="text-zinc-500 group-hover:text-white"/>
                    <span className="font-bold text-zinc-200 group-hover:text-white">
                      {uniform.name}
                    </span>
                  </div>
                </button>
              ))}
            </div>
          )}

          {/* ARMURERIE (Liste simple) */}
          {menuType === 'armurerie' && (
            <div className="flex flex-col gap-2 max-h-[300px] overflow-y-auto pr-2 custom-scrollbar">
               {(() => {
                 console.log('[NUI DEBUG ARMURERIE] data.packs:', data.packs, 'data.jobName:', data.jobName);
                 const packsEntries = Object.entries(data.packs || {});
                 console.log('[NUI DEBUG ARMURERIE] packsEntries:', packsEntries);
                 return packsEntries.map(([name, pack], index) => {
                   const handleClick = () => {
                     console.log('[NUI DEBUG CLICK] packName:', name, 'type:', typeof name, 'jobName:', data.jobName);
                     if (!name || name === '') {
                       console.error('[NUI ERROR] packName est vide!');
                       return;
                     }
                     post('giveWeaponPack', { packName: String(name), jobName: data.jobName });
                   };
                   return (
                     <button 
                       key={name || index} 
                       onClick={handleClick}
                       className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group animate-list-item"
                       style={{ animationDelay: `${index * 50}ms` }}
                     >
                       <span className="font-bold text-zinc-200 group-hover:text-white">{name || 'Nom manquant'}</span>
                       <Briefcase size={16} className="text-zinc-500 group-hover:text-white"/>
                     </button>
                   );
                 });
               })()}
            </div>
          )}

          {/* GARAGE (Avec sous-catégories) */}
          {menuType === 'garage' && (
            <div className="flex flex-col gap-2 max-h-[300px] overflow-y-auto pr-2 custom-scrollbar">
              {!selectedCategory ? (
                // Affichage des catégories
                <>
                  {data.vehicles && typeof data.vehicles === 'object' && !Array.isArray(data.vehicles) ? (
                    // Structure avec catégories
                    Object.entries(data.vehicles).map(([categoryName, vehicles], index) => (
                      <button 
                        key={categoryName} 
                        onClick={() => setSelectedCategory(categoryName)} 
                        className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group animate-list-item"
                        style={{ animationDelay: `${index * 50}ms` }}
                      >
                        <div>
                          <span className="block font-bold text-zinc-200 group-hover:text-white">{categoryName}</span>
                          <span className="text-xs text-zinc-500">{vehicles.length} véhicule{vehicles.length > 1 ? 's' : ''}</span>
                        </div>
                        <ArrowRightCircle size={16} className="text-zinc-500 group-hover:text-white"/>
                      </button>
                    ))
                  ) : (
                    // Structure simple (liste plate) - compatibilité avec l'ancien format
                    data.vehicles?.map((v, index) => (
                      <button 
                        key={v.model} 
                        onClick={() => post('spawnVehicle', { model: v.model })} 
                        className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group animate-list-item"
                        style={{ animationDelay: `${index * 50}ms` }}
                      >
                        <div>
                          <span className="block font-bold text-zinc-200 group-hover:text-white">{v.label}</span>
                          <span className="text-xs text-zinc-500 font-mono uppercase">{v.model}</span>
                        </div>
                        <Car size={16} className="text-zinc-500 group-hover:text-white"/>
                      </button>
                    ))
                  )}
                </>
              ) : (
                // Affichage des véhicules de la catégorie sélectionnée
                <>
                  <button 
                    onClick={() => setSelectedCategory(null)} 
                    className="flex items-center gap-2 p-3 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group mb-2"
                  >
                    <ArrowLeftCircle size={16} className="text-zinc-500 group-hover:text-white"/>
                    <span className="font-bold text-zinc-200 group-hover:text-white">Retour</span>
                  </button>
                  {data.vehicles && data.vehicles[selectedCategory]?.map((v, index) => (
                    <button 
                      key={v.model} 
                      onClick={() => post('spawnVehicle', { model: v.model })} 
                      className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group animate-list-item"
                      style={{ animationDelay: `${index * 50}ms` }}
                    >
                      <div>
                        <span className="block font-bold text-zinc-200 group-hover:text-white">{v.label}</span>
                        <span className="text-xs text-zinc-500 font-mono uppercase">{v.model}</span>
                      </div>
                      <Car size={16} className="text-zinc-500 group-hover:text-white"/>
                    </button>
                  ))}
                </>
              )}
            </div>
          )}

          {/* GESTION RH */}
          {menuType === 'rh' && (
            <div className="flex flex-col gap-2">
              {/* Barre de recherche */}
              <div className="relative mb-2">
                <Search size={16} className="absolute left-3 top-1/2 transform -translate-y-1/2 text-zinc-500" />
                <input
                  type="text"
                  placeholder="Rechercher un employé..."
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  className="w-full pl-10 pr-4 py-2 rounded bg-zinc-900/50 border border-white/5 text-zinc-200 placeholder-zinc-500 focus:outline-none focus:border-white/20 transition"
                />
              </div>
              
              <div className="flex flex-col gap-2 max-h-[450px] overflow-y-auto pr-2 custom-scrollbar">
                {(() => {
                  // Filtrer les employés selon la recherche
                  const filteredEmployees = data.employees && data.employees.length > 0
                    ? data.employees.filter(employee => {
                        if (!searchQuery.trim()) return true;
                        const query = searchQuery.toLowerCase();
                        return (
                          employee.name.toLowerCase().includes(query) ||
                          employee.gradeLabel.toLowerCase().includes(query) ||
                          employee.grade.toString().includes(query) ||
                          employee.id.toString().includes(query)
                        );
                      })
                    : [];
                  
                  return filteredEmployees.length > 0 ? (
                    filteredEmployees.map((employee, index) => {
                      const isOnline = employee.online !== false; // Par défaut, considérer comme en ligne si non spécifié
                      return (
                        <div
                          key={employee.id}
                          className="flex items-center justify-between p-4 rounded bg-zinc-800/50 border border-white/5 animate-list-item"
                          style={{ animationDelay: `${index * 50}ms` }}
                        >
                          <div className="flex items-center gap-3 flex-1">
                            <div className="relative">
                              <User size={20} className={isOnline ? "text-zinc-500" : "text-zinc-700"} />
                              {!isOnline && (
                                <div className="absolute -top-1 -right-1 w-2 h-2 bg-zinc-700 rounded-full border border-zinc-800" title="Hors ligne" />
                              )}
                            </div>
                            <div className="flex items-center gap-2 flex-1 relative">
                              {employee.gradeImage && (
                                <div className="relative">
                                  <img 
                                    src={employee.gradeImage.startsWith('./') ? employee.gradeImage : `./${employee.gradeImage}`}
                                    alt={employee.gradeLabel}
                                    className={`w-8 h-8 object-contain transition-all duration-500 ${
                                      gradeAnimations[employee.id] ? 'scale-110' : ''
                                    }`}
                                    onError={(e) => { e.target.style.display = 'none'; }}
                                  />
                                  {gradeAnimations[employee.id] && (
                                    <div className={`absolute -top-6 left-1/2 transform -translate-x-1/2 animate-grade-change ${
                                      gradeAnimations[employee.id] === 'up' ? 'text-green-400' : 'text-yellow-400'
                                    }`}>
                                      {gradeAnimations[employee.id] === 'up' ? (
                                        <ArrowUp size={16} className="drop-shadow-lg" />
                                      ) : (
                                        <ArrowDown size={16} className="drop-shadow-lg" />
                                      )}
                                    </div>
                                  )}
                                </div>
                              )}
                              <div className="flex-1 relative">
                                <div className="flex items-center gap-2">
                                  <span className={`block font-bold transition-all duration-500 ${
                                    gradeAnimations[employee.id] 
                                      ? gradeAnimations[employee.id] === 'up' ? 'text-green-400' : 'text-yellow-400'
                                      : isOnline ? 'text-zinc-200' : 'text-zinc-500'
                                  }`}>{employee.name}</span>
                                  {!isOnline && (
                                    <span className="text-xs text-zinc-600 italic">(Hors ligne)</span>
                                  )}
                                </div>
                                <div className="relative inline-block">
                                  <span className={`text-xs transition-all duration-500 ${
                                    gradeAnimations[employee.id] 
                                      ? gradeAnimations[employee.id] === 'up' ? 'text-green-500' : 'text-yellow-500'
                                      : 'text-zinc-500'
                                  } ${
                                    gradeAnimations[employee.id] ? 'animate-grade-text' : ''
                                  }`}>
                                    {employee.gradeLabel} (Grade {employee.grade})
                                  </span>
                                  {gradeAnimations[employee.id] && (
                                    <span className={`absolute -right-6 top-0 text-xs font-bold animate-grade-change ${
                                      gradeAnimations[employee.id] === 'up' ? 'text-green-400' : 'text-yellow-400'
                                    }`}>
                                      {gradeAnimations[employee.id] === 'up' ? '+' : '-'}
                                    </span>
                                  )}
                                </div>
                              </div>
                            </div>
                          </div>
                          {isOnline && (
                            <div className="flex items-center gap-2">
                              <button
                                onClick={() => post('promoteEmployee', { targetId: employee.id, jobName: data.jobName })}
                                className="p-2 rounded bg-green-600/20 hover:bg-green-600/30 border border-green-500/30 transition"
                                title="Promouvoir"
                              >
                                <ArrowUp size={16} className="text-green-400"/>
                              </button>
                              <button
                                onClick={() => post('demoteEmployee', { targetId: employee.id, jobName: data.jobName })}
                                className="p-2 rounded bg-yellow-600/20 hover:bg-yellow-600/30 border border-yellow-500/30 transition"
                                title="Rétrograder"
                              >
                                <ArrowDown size={16} className="text-yellow-400"/>
                              </button>
                              <button
                                onClick={() => post('fireEmployee', { targetId: employee.id, jobName: data.jobName })}
                                className="p-2 rounded bg-red-600/20 hover:bg-red-600/30 border border-red-500/30 transition"
                                title="Licencier"
                              >
                                <Trash2 size={16} className="text-red-400"/>
                              </button>
                            </div>
                          )}
                        </div>
                      );
                    })
                  ) : searchQuery.trim() ? (
                    <div className="text-center py-8">
                      <Search size={48} className="mx-auto mb-4 text-zinc-600"/>
                      <p className="text-zinc-400">Aucun employé trouvé pour "{searchQuery}"</p>
                    </div>
                  ) : (
                    <div className="text-center py-8">
                      <Users size={48} className="mx-auto mb-4 text-zinc-600"/>
                      <p className="text-zinc-400">Aucun employé connecté</p>
                    </div>
                  );
                })()}
              </div>
              
              {/* Compteur d'employés */}
              {data.employees && data.employees.length > 0 && (
                <div className="mt-2 text-xs text-zinc-500 text-center">
                  {searchQuery.trim() 
                    ? `${data.employees.filter(e => {
                        const q = searchQuery.toLowerCase();
                        return e.name.toLowerCase().includes(q) || 
                               e.gradeLabel.toLowerCase().includes(q) || 
                               e.grade.toString().includes(q) || 
                               e.id.toString().includes(q);
                      }).length} sur ${data.employees.length} employé(s)`
                    : `${data.employees.length} employé(s) connecté(s)`
                  }
                </div>
              )}
            </div>
          )}

          {/* MENU ADMIN */}
          {menuType === 'admin' && (
            <div className="flex flex-col gap-4">
              {/* Statistiques - Toujours afficher même si pas de joueurs */}
              {(() => {
                // Utiliser les stats mémorisées ou les stats actuelles
                const stats = adminStats || data.stats;
                const hasStats = stats && typeof stats === 'object' && !Array.isArray(stats) && Object.keys(stats).length > 0;
                
                console.log('[ADMIN MENU RENDER] Rendu. adminStats:', adminStats, 'data.stats:', data.stats, 'stats finales:', stats);
                console.log('[ADMIN MENU RENDER] hasStats:', hasStats);
                
                return hasStats ? (
                  <div className="grid grid-cols-2 gap-2 max-h-[400px] overflow-y-auto pr-2 custom-scrollbar">
                    {Object.entries(stats).map(([jobName, jobStats]) => (
                      <div key={jobName} className="p-4 rounded bg-zinc-800/50 border border-white/5 animate-list-item">
                        <div className="flex items-center justify-between mb-2">
                          <span className="font-bold text-zinc-200">{jobStats.label || jobName}</span>
                          <BarChart3 size={16} className="text-zinc-500" />
                        </div>
                        <div className="space-y-1 text-xs">
                          <div className="flex justify-between">
                            <span className="text-zinc-400">En ligne:</span>
                            <span className="text-green-400 font-bold">{jobStats.online !== undefined ? jobStats.online : 0}</span>
                          </div>
                          <div className="flex justify-between">
                            <span className="text-zinc-400">Hors ligne:</span>
                            <span className="text-zinc-500 font-bold">{jobStats.offline !== undefined ? jobStats.offline : 0}</span>
                          </div>
                          <div className="flex justify-between">
                            <span className="text-zinc-400">Total:</span>
                            <span className="text-zinc-200 font-bold">{jobStats.total !== undefined ? jobStats.total : 0}</span>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                ) : (
                  <div className="text-center py-8">
                    <BarChart3 size={48} className="mx-auto mb-4 text-zinc-600"/>
                    <p className="text-zinc-400">Chargement des statistiques...</p>
                    <p className="text-xs text-zinc-600 mt-2">
                      Debug: adminStats = {adminStats ? 'présent' : 'absent'} | data.stats = {data.stats ? 'présent' : 'absent'} | Type: {typeof stats} | Clés: {stats ? Object.keys(stats).length : 0}
                    </p>
                  </div>
                );
              })()}
            </div>
          )}

        </div>
        </div>
        </div>
      )}
    </>
  );
}

export default App;