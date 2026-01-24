import React, { useState, useEffect, useMemo } from 'react';
import { Shield, X, Check, User, Briefcase, Car, LogOut, UserX, Lock, Users, ArrowRightCircle, ArrowLeftCircle, UserPlus, Building2, ArrowUp, ArrowDown, Trash2, Search, Settings, BarChart3, ChevronRight, ChevronLeft, LayoutDashboard, Save } from 'lucide-react';
import HUD from './components/HUD';

// Fonction helper pour GetParentResourceName (FiveM NUI)
const GetParentResourceName = () => {
  if (window.GetParentResourceName) {
    return window.GetParentResourceName();
  }
  return 'TSPD';
};

function App() {
  const [visible, setVisible] = useState(false);
  const [menuType, setMenuType] = useState(null);
  const [data, setData] = useState({});
  const [isMenuClosing, setIsMenuClosing] = useState(false);
  // État pour le texte flottant 3D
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
  // Admin : onglet actif, recherche dashboard, brouillons job/grade
  const [adminTab, setAdminTab] = useState('stats');
  const [adminPlayerSearch, setAdminPlayerSearch] = useState('');
  const [editingDrafts, setEditingDrafts] = useState({});

  const post = React.useCallback((endpoint, body = {}) => {
    fetch(`https://${GetParentResourceName()}/${endpoint}`, {
      method: 'POST',
      body: JSON.stringify(body)
    });
    
    // Protection : Ne jamais fermer le menu admin automatiquement via post
    if (['promoteEmployee', 'demoteEmployee', 'fireEmployee', 'adminGetJobStats', 'updateTheme', 'adminSetPlayerJobGrade'].includes(endpoint)) {
      return;
    }

    setMenuType(currentMenuType => {
      if (currentMenuType !== 'admin') {
        // Fermeture du menu normal avec animation
        setIsMenuClosing(true);
        setTimeout(() => {
            setVisible(false);
            setIsMenuClosing(false);
        }, 200);
      }
      return currentMenuType;
    });
  }, []);

  useEffect(() => {
    const handleMessage = (event) => {
      if (!event.data || !event.data.action) return;
      
      const action = event.data.action;

      if (action === "openMenu") {
        setIsMenuClosing(false);
        setMenuType(event.data.type);
        setData(event.data.data || {});
        setVisible(true);
        
        // Réinitialisations contextuelles
        if (event.data.type === 'rh') setSearchQuery('');
        if (event.data.type === 'garage') setSelectedCategory(null);
        if (event.data.type === 'admin') {
          setSearchQuery('');
          setAdminTab('stats');
          setAdminPlayerSearch('');
          setEditingDrafts({});
        }

      } else if (action === "updateAdminPlayers") {
        if (menuType !== 'admin') return;
        setData(prev => ({ ...prev, players: event.data.players || [] }));

      } else if (action === "updateEmployees") {
        if (menuType === 'admin') return; // Protection admin

        setData(prevData => {
          const prevEmployees = prevData.employees || [];
          const newEmployees = event.data.employees || [];
          const animations = {};
          
          // Détection animations grades
          if (prevEmployees.length > 0 && newEmployees.length > 0) {
            newEmployees.forEach(newEmp => {
              const prevEmp = prevEmployees.find(emp => Number(emp.id) === Number(newEmp.id));
              if (prevEmp) {
                const prevGrade = Number(prevEmp.grade);
                const newGrade = Number(newEmp.grade);
                if (prevGrade !== newGrade) {
                  animations[newEmp.id] = newGrade > prevGrade ? 'up' : 'down';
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
          
          if (Object.keys(animations).length > 0) {
            setGradeAnimations(prev => ({ ...prev, ...animations }));
          }
          
          return {
            ...prevData,
            employees: newEmployees,
            jobName: event.data.jobName,
            label: event.data.label,
            color: event.data.color
          };
        });

      } else if (action === "checkMenuType") {
        if (menuType !== 'admin') {
          fetch(`https://${GetParentResourceName()}/closeMenu`, { method: 'POST' });
        }
      } else if (action === "hideUI" || action === "closeMenu") {
        // Permettre la fermeture du menu admin
        setIsMenuClosing(true);
        setTimeout(() => {
            setVisible(false);
            setIsMenuClosing(false);
            setMenuType(null);
            setData({});
        }, 200);

      } else if (action === "updateFloatingText") {
        setFloatingText({ x: event.data.x, y: event.data.y, text: event.data.text, visible: true });
      } else if (action === "hideFloatingText") {
        setFloatingText(prev => ({ ...prev, visible: false }));
      }
    };

    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, [menuType, visible]);

  const closeUI = () => {
    // Ne pas fermer le menu admin via le bouton X
    if (menuType === 'admin') {
      return;
    }
    setIsMenuClosing(true);
    fetch(`https://${GetParentResourceName()}/closeMenu`, { method: 'POST' });
    setTimeout(() => {
        setVisible(false);
        setIsMenuClosing(false);
        setMenuType(null);
        setData({});
    }, 200);
  };

  const accentColor = data.color || '#3b82f6';
  
  // Mémoriser les stats admin
  const adminStats = useMemo(() => {
    if (menuType === 'admin' && data.stats) {
      return data.stats;
    }
    return null;
  }, [menuType, data.stats]);

  const formatFiveMText = (text) => {
    if (!text) return { __html: '' };
    let formatted = text
      .replace(/~INPUT_CONTEXT~/g, '<span class="inline-flex items-center justify-center bg-white text-black rounded-sm px-1.5 h-5 min-w-[20px] text-xs font-black mx-1 align-middle shadow-sm transform -translate-y-[1px]">E</span>')
      .replace(/~b~/g, '<span class="text-blue-400 font-bold">')
      .replace(/~g~/g, '<span class="text-green-400 font-bold">')
      .replace(/~r~/g, '<span class="text-red-400 font-bold">')
      .replace(/~y~/g, '<span class="text-yellow-400 font-bold">')
      .replace(/~o~/g, '<span class="text-orange-400 font-bold">')
      .replace(/~s~/g, '</span>');
    return { __html: formatted };
  };

  return (
    <>
      <HUD />

      {/* Texte flottant 3D */}
      {floatingText.visible && !visible && (
        <div 
            className="fixed z-40 pointer-events-none transform -translate-x-1/2 -translate-y-1/2"
            style={{ left: `${floatingText.x * 100}%`, top: `${floatingText.y * 100}%` }}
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

      {/* Menu Admin - Tablette centrée */}
      {menuType === 'admin' && visible && (
        <div className="fixed inset-0 z-[60] flex items-center justify-center bg-transparent admin-tablet-overlay">
          <div className="admin-tablet animate-menu-enter flex flex-col rounded-2xl border border-white/10 bg-transparent shadow-2xl overflow-hidden">
            {/* En-tête admin */}
            <div className="border-b border-white/10 bg-black/20 backdrop-blur-md px-3 py-2.5 flex-shrink-0">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <Settings className="text-white" size={18} />
                  <div>
                    <h1 className="text-base font-bold text-white">Administration</h1>
                    <p className="text-xs text-zinc-400">{adminTab === 'stats' ? 'Statistiques des jobs' : 'Dashboard joueurs'}</p>
                  </div>
                </div>
                <button 
                  onClick={() => { fetch(`https://${GetParentResourceName()}/closeMenu`, { method: 'POST' }); }}
                  className="p-1.5 rounded-lg hover:bg-black/20 backdrop-blur-sm transition text-zinc-400 hover:text-white"
                  title="Fermer"
                >
                  <X size={16} />
                </button>
              </div>
              {/* Onglets */}
              <div className="flex gap-1.5 mt-2.5">
                <button
                  onClick={() => setAdminTab('stats')}
                  className={`px-3 py-1.5 rounded-lg text-sm font-medium transition flex items-center gap-1.5 ${adminTab === 'stats' ? 'bg-black/30 backdrop-blur-sm text-white border border-white/10' : 'text-zinc-400 hover:text-white hover:bg-black/20'}`}
                >
                  <BarChart3 size={14} />
                  Stats
                </button>
                <button
                  onClick={() => setAdminTab('dashboard')}
                  className={`px-3 py-1.5 rounded-lg text-sm font-medium transition flex items-center gap-1.5 ${adminTab === 'dashboard' ? 'bg-black/30 backdrop-blur-sm text-white border border-white/10' : 'text-zinc-400 hover:text-white hover:bg-black/20'}`}
                >
                  <LayoutDashboard size={14} />
                  Dashboard
                </button>
              </div>
            </div>

            {/* Contenu */}
            <div className="flex-1 min-h-0 overflow-hidden flex flex-col">
              {adminTab === 'stats' && (
                <div className="flex-1 overflow-y-auto p-3 custom-scrollbar">
                  {(() => {
                    const stats = adminStats || data.stats;
                    const hasStats = stats && typeof stats === 'object' && !Array.isArray(stats) && Object.keys(stats).length > 0;
                    return hasStats ? (
                      <div className="grid grid-cols-2 gap-2">
                        {Object.entries(stats).map(([jobName, jobStats]) => (
                          <div key={jobName} className="p-3 rounded-lg bg-black/20 backdrop-blur-sm border border-white/10 hover:border-white/20 transition">
                            <div className="flex items-center justify-between mb-2">
                              <h3 className="font-bold text-sm text-white truncate flex-1 mr-1">{jobStats.label || jobName}</h3>
                              <div className="w-2 h-2 rounded-full flex-shrink-0" style={{ backgroundColor: data.jobs?.[jobName]?.color || '#6366f1' }} />
                            </div>
                            <div className="space-y-1.5">
                              <div className="flex items-center justify-between text-xs">
                                <span className="text-zinc-400">En ligne</span>
                                <span className="font-bold text-green-400">{jobStats.online !== undefined ? jobStats.online : 0}</span>
                              </div>
                              <div className="flex items-center justify-between text-xs">
                                <span className="text-zinc-400">Hors ligne</span>
                                <span className="font-bold text-zinc-500">{jobStats.offline !== undefined ? jobStats.offline : 0}</span>
                              </div>
                              <div className="pt-1.5 border-t border-white/10 flex items-center justify-between text-xs">
                                <span className="font-medium text-zinc-300">Total</span>
                                <span className="font-bold text-white">{jobStats.total !== undefined ? jobStats.total : 0}</span>
                              </div>
                            </div>
                          </div>
                        ))}
                      </div>
                    ) : (
                      <div className="flex items-center justify-center h-full min-h-[200px]">
                        <div className="text-center">
                          <BarChart3 size={40} className="mx-auto mb-2 text-zinc-600"/>
                          <p className="text-zinc-400 text-sm">Chargement des statistiques...</p>
                        </div>
                      </div>
                    );
                  })()}
                </div>
              )}

              {adminTab === 'dashboard' && (
                <div className="flex-1 flex flex-col min-h-0 overflow-hidden">
                  <div className="px-3 pt-3 flex-shrink-0">
                    <div className="relative">
                      <Search size={14} className="absolute left-2.5 top-1/2 -translate-y-1/2 text-zinc-500" />
                      <input
                        type="text"
                        placeholder="Rechercher un joueur (nom, job, grade...)"
                        value={adminPlayerSearch}
                        onChange={(e) => setAdminPlayerSearch(e.target.value)}
                        className="w-full pl-8 pr-3 py-2 rounded-lg bg-black/20 backdrop-blur-sm border border-white/10 text-zinc-200 placeholder-zinc-500 text-sm focus:outline-none focus:border-white/20 transition"
                      />
                    </div>
                  </div>
                  <div className="flex-1 overflow-y-auto p-3 custom-scrollbar">
                    {(() => {
                      const players = data.players || [];
                      const jobs = data.jobs || {};
                      const q = (adminPlayerSearch || '').trim().toLowerCase();
                      const filtered = q
                        ? players.filter(p => 
                            (p.name || '').toLowerCase().includes(q) ||
                            (p.jobLabel || '').toLowerCase().includes(q) ||
                            (p.gradeLabel || '').toLowerCase().includes(q) ||
                            (p.job || '').toLowerCase().includes(q) ||
                            (p.identifier || '').toLowerCase().includes(q)
                          )
                        : players;
                      const jobKeys = ['unemployed', ...Object.keys(jobs).filter(k => k !== 'unemployed')];
                      return filtered.length > 0 ? (
                        <div className="space-y-2">
                          {filtered.map((p) => {
                            const draft = editingDrafts[p.identifier];
                            const jobName = draft?.jobName ?? p.job;
                            const grade = draft?.grade ?? p.job_grade;
                            const grades = jobs[jobName]?.grades || { '0': 'Civil' };
                            const gradeOpts = Object.entries(grades).map(([g, lbl]) => ({ g: parseInt(g, 10) || 0, lbl }));
                            gradeOpts.sort((a, b) => a.g - b.g);
                            return (
                              <div key={p.identifier} className="p-3 rounded-lg bg-black/20 backdrop-blur-sm border border-white/10 flex flex-wrap items-center gap-2">
                                <div className="flex items-center gap-2 min-w-0 flex-1">
                                  <User size={14} className={p.online ? 'text-zinc-500' : 'text-zinc-700 flex-shrink-0'} />
                                  <span className="text-sm font-medium text-white truncate">{p.name || '—'}</span>
                                  {!p.online && <span className="text-[10px] text-zinc-500 italic flex-shrink-0">Hors ligne</span>}
                                </div>
                                <div className="flex items-center gap-2 flex-wrap">
                                  <select
                                    value={jobName}
                                    onChange={(e) => {
                                      const j = e.target.value;
                                      setEditingDrafts(prev => ({
                                        ...prev,
                                        [p.identifier]: { ...(prev[p.identifier] || {}), jobName: j, grade: 0 }
                                      }));
                                    }}
                                    className="px-2 py-1 rounded admin-select text-[11px] focus:outline-none min-w-[100px]"
                                  >
                                    {jobKeys.map(k => (
                                      <option key={k} value={k}>{jobs[k]?.label || (k === 'unemployed' ? 'Sans emploi' : k)}</option>
                                    ))}
                                  </select>
                                  <select
                                    value={grade}
                                    onChange={(e) => {
                                      const g = parseInt(e.target.value, 10);
                                      setEditingDrafts(prev => ({
                                        ...prev,
                                        [p.identifier]: { ...(prev[p.identifier] || {}), jobName, grade: g }
                                      }));
                                    }}
                                    className="px-2 py-1 rounded admin-select text-[11px] focus:outline-none min-w-[90px]"
                                  >
                                    {gradeOpts.map(({ g, lbl }) => (
                                      <option key={g} value={g}>{lbl}</option>
                                    ))}
                                  </select>
                                  <button
                                    onClick={() => {
                                      const finalJobName = draft?.jobName ?? p.job;
                                      const finalGrade = draft?.grade ?? p.job_grade;
                                      console.log('Saving:', { identifier: p.identifier, jobName: finalJobName, grade: finalGrade });
                                      post('adminSetPlayerJobGrade', { 
                                        identifier: p.identifier, 
                                        jobName: finalJobName, 
                                        grade: finalGrade 
                                      });
                                      setEditingDrafts(prev => { const u = { ...prev }; delete u[p.identifier]; return u; });
                                    }}
                                    className="p-1.5 rounded bg-green-600/20 hover:bg-green-600/30 border border-green-500/30 transition"
                                    title="Enregistrer"
                                  >
                                    <Save size={12} className="text-green-400" />
                                  </button>
                                </div>
                              </div>
                            );
                          })}
                        </div>
                      ) : (
                        <div className="flex items-center justify-center min-h-[200px]">
                          <div className="text-center">
                            <Users size={40} className="mx-auto mb-2 text-zinc-600" />
                            <p className="text-zinc-400 text-sm">
                              {players.length === 0 ? 'Chargement des joueurs...' : q ? `Aucun joueur pour "${adminPlayerSearch}"` : 'Aucun joueur'}
                            </p>
                          </div>
                        </div>
                      );
                    })()}
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    
      {/* Menu principal (autres menus) */}
      {(visible || isMenuClosing) && menuType !== 'admin' && (
        <div className={`fixed inset-0 z-50 flex items-center justify-center bg-black/20 transition-opacity duration-300 ${isMenuClosing ? 'opacity-0' : 'opacity-100'}`}>
      
      {/* Carte du menu */}
      <div className={`relative w-[500px] overflow-hidden rounded-xl bg-zinc-900 shadow-2xl border border-white/10 transform transition-all ${isMenuClosing ? 'animate-menu-exit' : 'animate-menu-enter'}`}>
        
        {/* En-tête */}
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
                <div className="text-center py-4">
                  {data.whitelisted ? (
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

          {/* VESTIAIRE - Suppression de animate-list-item pour éviter les bugs */}
          {menuType === 'vestiaire' && (
            <div className="flex flex-col gap-2 max-h-[500px] overflow-y-auto pr-2 custom-scrollbar">
              {data.uniforms && data.uniforms.map((uniform, index) => (
                <button
                  key={index}
                  onClick={() => post('putUniform', { uniformName: uniform.name, jobName: data.jobName })}
                  className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group"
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

          {/* ARMURERIE */}
          {menuType === 'armurerie' && (
            <div className="flex flex-col gap-2 max-h-[300px] overflow-y-auto pr-2 custom-scrollbar">
               {(() => {
                 const packsEntries = Object.entries(data.packs || {});
                 return packsEntries.map(([name, pack], index) => (
                     <button 
                       key={name || index} 
                       onClick={() => post('giveWeaponPack', { packName: String(name), jobName: data.jobName })}
                       className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group"
                     >
                       <span className="font-bold text-zinc-200 group-hover:text-white">{name || 'Nom manquant'}</span>
                       <Briefcase size={16} className="text-zinc-500 group-hover:text-white"/>
                     </button>
                 ));
               })()}
            </div>
          )}

          {/* GARAGE */}
          {menuType === 'garage' && (
            <div className="flex flex-col gap-2 max-h-[300px] overflow-y-auto pr-2 custom-scrollbar">
              {!selectedCategory ? (
                <>
                  {data.vehicles && typeof data.vehicles === 'object' && !Array.isArray(data.vehicles) ? (
                    Object.entries(data.vehicles).map(([categoryName, vehicles], index) => (
                      <button 
                        key={categoryName} 
                        onClick={() => setSelectedCategory(categoryName)} 
                        className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group"
                      >
                        <div>
                          <span className="block font-bold text-zinc-200 group-hover:text-white">{categoryName}</span>
                          <span className="text-xs text-zinc-500">{vehicles.length} véhicule{vehicles.length > 1 ? 's' : ''}</span>
                        </div>
                        <ArrowRightCircle size={16} className="text-zinc-500 group-hover:text-white"/>
                      </button>
                    ))
                  ) : (
                    data.vehicles?.map((v, index) => (
                      <button 
                        key={v.model} 
                        onClick={() => post('spawnVehicle', { model: v.model })} 
                        className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group"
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
                      className="flex items-center justify-between p-4 rounded bg-zinc-800/50 hover:bg-zinc-800 border border-white/5 transition text-left group"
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
                      const isOnline = employee.online !== false;
                      return (
                        <div
                          key={employee.id}
                          className="flex items-center justify-between p-4 rounded bg-zinc-800/50 border border-white/5"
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
                          <div className="flex items-center gap-2">
                            <button
                              onClick={() => post('promoteEmployee', { targetId: employee.id, jobName: data.jobName })}
                              className="p-2 rounded bg-green-600/20 hover:bg-green-600/30 border border-green-500/30 transition"
                              title={isOnline ? 'Promouvoir' : 'Promouvoir (hors ligne)'}
                            >
                              <ArrowUp size={16} className="text-green-400"/>
                            </button>
                            <button
                              onClick={() => post('demoteEmployee', { targetId: employee.id, jobName: data.jobName })}
                              className="p-2 rounded bg-yellow-600/20 hover:bg-yellow-600/30 border border-yellow-500/30 transition"
                              title={isOnline ? 'Rétrograder' : 'Rétrograder (hors ligne)'}
                            >
                              <ArrowDown size={16} className="text-yellow-400"/>
                            </button>
                            <button
                              onClick={() => post('fireEmployee', { targetId: employee.id, jobName: data.jobName })}
                              className="p-2 rounded bg-red-600/20 hover:bg-red-600/30 border border-red-500/30 transition"
                              title={isOnline ? 'Licencier' : 'Licencier (hors ligne)'}
                            >
                              <Trash2 size={16} className="text-red-400"/>
                            </button>
                          </div>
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


        </div>
        </div>
        </div>
      )}
    </>
  );
}

export default App;