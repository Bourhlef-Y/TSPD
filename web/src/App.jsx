import React, { useState, useEffect } from 'react';
import { Shield, X, Check, User, Briefcase, Car, LogOut, UserX, Lock, Search, Users, ArrowRightCircle, ArrowLeftCircle, CreditCard, FileText } from 'lucide-react';
import HUD from './components/HUD';

function App() {
  const [visible, setVisible] = useState(false);
  const [radialVisible, setRadialVisible] = useState(false);
  const [menuType, setMenuType] = useState(null);
  const [data, setData] = useState({});
  const [radialActions, setRadialActions] = useState([]);
  const [radialColor, setRadialColor] = useState('#3b82f6');
  const [hover, setHover] = useState(-1);
  const [degree, setDegree] = useState(180);
  const [isClosing, setIsClosing] = useState(false);
  const [isMenuClosing, setIsMenuClosing] = useState(false);
  // État pour le texte flottant 3D (World to Screen)
  const [floatingText, setFloatingText] = useState({ x: 0, y: 0, text: '', visible: false });
  // État pour la catégorie de véhicule sélectionnée
  const [selectedCategory, setSelectedCategory] = useState(null);

  const post = React.useCallback((endpoint, body = {}) => {
    // Si c'est une fermeture, lancer l'animation
    if (endpoint === 'closeRadialMenu') {
        setIsClosing(true);
        setTimeout(() => {
            fetch(`https://${GetParentResourceName()}/${endpoint}`, {
                method: 'POST',
                body: JSON.stringify(body)
            });
            setRadialVisible(false);
            setHover(-1);
            setIsClosing(false);
        }, 150); // Durée de l'animation de sortie
        return;
    }

    // Pour les autres actions (executeAction), fermer aussi avec animation
    if (endpoint === 'executeAction') {
        setIsClosing(true);
        fetch(`https://${GetParentResourceName()}/${endpoint}`, {
            method: 'POST',
            body: JSON.stringify(body)
        });
        setTimeout(() => {
            setRadialVisible(false);
            setHover(-1);
            setIsClosing(false);
        }, 150);
        return;
    }

    fetch(`https://${GetParentResourceName()}/${endpoint}`, {
      method: 'POST',
      body: JSON.stringify(body)
    });
    
    // Fermeture du menu normal avec animation
    setIsMenuClosing(true);
    setTimeout(() => {
        setVisible(false);
        setIsMenuClosing(false);
        setHover(-1);
    }, 200);
  }, []);

  useEffect(() => {
    if (radialVisible) {
        setDegree(180);
        setHover(-1);
    }
  }, [radialVisible]);

  const handleHover = (index) => {
    if (radialActions.length === 0) return;
    let nextDeg = (360 / radialActions.length) * index;
    // Rotation simple : aligne le cutout (top) avec l'item (qui commence top)
    setDegree(nextDeg); 
    setHover(index);
  };

  useEffect(() => {
    const handleMessage = (event) => {
      if (event.data.action === "openMenu") {
        setMenuType(event.data.type);
        setData(event.data.data);
        setVisible(true);
        setIsMenuClosing(false);
        setRadialVisible(false);
        // Réinitialiser la catégorie sélectionnée quand on ouvre le menu garage
        if (event.data.type === 'garage') {
          setSelectedCategory(null);
        }
      } else if (event.data.action === "openRadialMenu") {
        setRadialActions(event.data.actions || []);
        setRadialColor(event.data.color || '#3b82f6');
        setRadialVisible(true);
        setVisible(false);
        setHover(-1);
      } else if (event.data.action === "hideUI" || event.data.action === "closeMenu") {
        setIsMenuClosing(true);
        setTimeout(() => {
            setVisible(false);
            setIsMenuClosing(false);
            setHover(-1);
        }, 200);
      } else if (event.data.action === "closeRadialMenu") {
        // Fermer uniquement le menu radial, pas le menu normal
        // Déclencher l'animation de fermeture
        setIsClosing(true);
        setTimeout(() => {
            setRadialVisible(false);
            setHover(-1);
            setIsClosing(false);
        }, 150);
      } else if (event.data.action === "updateFloatingText") {
        setFloatingText({ x: event.data.x, y: event.data.y, text: event.data.text, visible: true });
      } else if (event.data.action === "hideFloatingText") {
        setFloatingText(prev => ({ ...prev, visible: false }));
      }
    };
    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, []);

  // Gestion de la fermeture avec la touche X
  useEffect(() => {
    if (!radialVisible) return;

    const handleKeyDown = (e) => {
      if (e.key.toLowerCase() === 'x' && !isClosing) {
        post('closeRadialMenu');
      }
    };

    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [radialVisible, post]);

  const closeUI = () => {
    setIsMenuClosing(true);
    fetch(`https://${GetParentResourceName()}/closeMenu`, { method: 'POST' });
    setTimeout(() => {
        setVisible(false);
        setIsMenuClosing(false);
    }, 200);
  };

  // Fonction pour obtenir l'icône du menu radial
  const getRadialIcon = (iconName) => {
    switch(iconName) {
      case 'handcuff': return Lock;
      case 'search': return Search;
      case 'escort': return Users;
      case 'put_in_vehicle': return ArrowRightCircle;
      case 'out_the_vehicle': return ArrowLeftCircle;
      case 'identity_card': return CreditCard;
      case 'fine': return FileText;
      case 'car': return Car;
      default: return Shield;
    }
  };

  // Calculs pour le menu radial supprimés car gérés par handleHover
  // const radius = 150;
  // const anglePerItem = radialActions.length > 0 ? (2 * Math.PI) / radialActions.length : 0;

  const accentColor = data.color || '#3b82f6';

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

  // --- MATHS POUR LE MENU RADIAL SVG ---
  function polarToCartesian(centerX, centerY, radius, angleInDegrees) {
    var angleInRadians = (angleInDegrees - 90) * Math.PI / 180.0;
    return {
      x: centerX + (radius * Math.cos(angleInRadians)),
      y: centerY + (radius * Math.sin(angleInRadians))
    };
  }

  function describeArc(x, y, innerRadius, outerRadius, startAngle, endAngle) {
      var start = polarToCartesian(x, y, outerRadius, endAngle);
      var end = polarToCartesian(x, y, outerRadius, startAngle);
      var start2 = polarToCartesian(x, y, innerRadius, endAngle);
      var end2 = polarToCartesian(x, y, innerRadius, startAngle);

      var largeArcFlag = endAngle - startAngle <= 180 ? "0" : "1";

      var d = [
          "M", start.x, start.y, 
          "A", outerRadius, outerRadius, 0, largeArcFlag, 0, end.x, end.y,
          "L", end2.x, end2.y,
          "A", innerRadius, innerRadius, 0, largeArcFlag, 1, start2.x, start2.y,
          "Z"
      ].join(" ");

      return d;
  }
  // -------------------------------------

  // Le HUD s'affiche toujours
  return (
    <>
      <HUD />

      {/* Texte flottant 3D (World to Screen) */}
      {floatingText.visible && !visible && !radialVisible && (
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
      
      {/* Menu radial MODERNISÉ (Segmented) */}
      {radialVisible && radialActions.length > 0 && (
        <div className={`fixed inset-0 z-50 flex items-center justify-center ${isClosing ? 'animate-radial-exit' : 'animate-radial-enter'}`}>
          <div className="relative w-[500px] h-[500px] flex justify-center items-center font-sans">
            
            <svg width="500" height="500" viewBox="0 0 500 500" className="absolute top-0 left-0 drop-shadow-2xl">
                <defs>
                    <filter id="glow" x="-20%" y="-20%" width="140%" height="140%">
                        <feGaussianBlur stdDeviation="4" result="blur" />
                        <feComposite in="SourceGraphic" in2="blur" operator="over" />
                    </filter>
                </defs>
                {radialActions.map((action, index) => {
                    const totalItems = radialActions.length;
                    const gap = 4; // Espace entre les segments en degrés
                    const anglePerItem = 360 / totalItems;
                    const startAngle = (index * anglePerItem) + (gap / 2);
                    const endAngle = ((index + 1) * anglePerItem) - (gap / 2);
                    
                    const isHovered = hover === index;
                    
                    // Rayons dynamiques pour l'animation
                    const innerR = isHovered ? 85 : 90;
                    const outerR = isHovered ? 175 : 170;

                    return (
                        <g 
                            key={index} 
                            onClick={() => post('executeAction', { action: action.action })}
                            onMouseEnter={() => setHover(index)}
                            onMouseLeave={() => setHover(-1)}
                            className="cursor-pointer transition-all duration-300"
                            style={{ transformOrigin: '250px 250px' }}
                        >
                            <path 
                                d={describeArc(250, 250, innerR, outerR, startAngle, endAngle)} 
                                fill={isHovered ? "rgba(37, 99, 235, 0.9)" : "rgba(24, 24, 27, 0.85)"}
                                stroke={isHovered ? "white" : "rgba(255,255,255,0.1)"}
                                strokeWidth={isHovered ? "2" : "1"}
                                className="transition-all duration-200 ease-out"
                                filter={isHovered ? "url(#glow)" : ""}
                            />
                        </g>
                    );
                })}
            </svg>

            {/* Icônes positionnées */}
            {radialActions.map((action, index) => {
                const IconComponent = getRadialIcon(action.icon);
                const angle = (index * (360 / radialActions.length)) + (360 / radialActions.length / 2) - 90; // -90 pour commencer en haut
                const radius = 130; // Distance du centre
                const x = 250 + radius * Math.cos(angle * Math.PI / 180);
                const y = 250 + radius * Math.sin(angle * Math.PI / 180);
                
                const isHovered = hover === index;

                return (
                    <div
                        key={index}
                        className={`absolute pointer-events-none transition-all duration-200 flex flex-col items-center justify-center gap-1
                            ${isHovered ? 'scale-125 text-white z-20' : 'text-zinc-400 scale-100 z-10'}`}
                        style={{ 
                            left: x, 
                            top: y, 
                            transform: 'translate(-50%, -50%)',
                            textShadow: isHovered ? '0 0 10px rgba(255,255,255,0.8)' : 'none'
                        }}
                    >
                        <IconComponent size={isHovered ? 32 : 28} strokeWidth={isHovered ? 2.5 : 2} />
                    </div>
                );
            })}

            {/* Centre Hub */}
            <div className="absolute w-[150px] h-[150px] rounded-full bg-zinc-900 border-4 border-zinc-800 shadow-[0_0_30px_rgba(0,0,0,0.5)] flex flex-col justify-center items-center z-30 pointer-events-none">
                <div className="absolute inset-0 rounded-full border border-white/5"></div>
                
                {hover >= 0 ? (
                    <div className="text-center animate-fade-in px-2">
                        <span className="block text-blue-500 text-xs font-bold tracking-widest mb-1">ACTION</span>
                        <span className="block text-white font-black text-lg uppercase leading-tight tracking-wide">
                            {radialActions[hover]?.label}
                        </span>
                    </div>
                ) : (
                    <div className="text-center opacity-50">
                        <Shield size={40} className="text-zinc-500 mb-1 mx-auto" />
                        <span className="text-[10px] font-bold tracking-[0.2em] text-zinc-500">SYSTEM</span>
                    </div>
                )}
            </div>

          </div>
        </div>
      )}
    
      {/* Menu normal */}
      {(visible || isMenuClosing) && (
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
             </div>
             <div>
               <h3 className="text-xs font-bold uppercase tracking-widest text-zinc-400">{data.label}</h3>
               <h1 className="text-2xl font-black italic text-white tracking-tighter uppercase">
                 {menuType === 'accueil' ? "Recrutement" : menuType === 'interaction' ? "Actions" : menuType}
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
                // Si le joueur n'a pas le job, proposer de le rejoindre
                <div className="text-center py-4">
                  <p className="text-zinc-400 mb-6 text-sm">
                    En signant ce contrat, vous rejoignez les rangs officiels de la <span className="text-white font-bold">{data.label}</span>.
                  </p>
                  <button 
                    onClick={() => post('confirmJob', { job: data.job })}
                    className="w-full py-4 rounded-lg bg-white hover:bg-zinc-200 text-black font-black uppercase tracking-wider transition transform active:scale-95 flex items-center justify-center gap-2"
                  >
                    <span>Signer le contrat</span>
                    <Check size={18} strokeWidth={3} />
                  </button>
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
               {Object.entries(data.packs || {}).map(([name, pack], index) => (
                  <button 
                    key={name} 
                    onClick={() => post('giveWeaponPack', { weapons: pack })} 
                    className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group animate-list-item"
                    style={{ animationDelay: `${index * 50}ms` }}
                  >
                    <span className="font-bold text-zinc-200 group-hover:text-white">{name}</span>
                    <Briefcase size={16} className="text-zinc-500 group-hover:text-white"/>
                  </button>
               ))}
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


        </div>
        </div>
        </div>
      )}
    </>
  );
}

export default App;