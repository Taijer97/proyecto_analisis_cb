import { useEffect, useState } from 'react';
import { BrowserRouter as Router, Routes, Route, Link } from 'react-router-dom';
import { Activity, Compass, Settings, FileText, Shield, RefreshCw, Building2, Database, Megaphone, Download, LogOut, KeyRound } from 'lucide-react';
import { API_BASE_URL, getUser, logout } from './services/auth';
import NocMonitor from './features/noc/components/NocMonitor';
import GpsMap from './features/map/components/GpsMap';
import UsersManagement from './features/admin/UsersManagement';
import SedesManagement from './features/admin/SedesManagement';
import DataUgelManagement from './features/admin/DataUgelManagement';
import ComunicadosManagement from './features/admin/ComunicadosManagement';
import VersionsManagement from './features/admin/VersionsManagement';
import ChangePasswordModal from './features/auth/ChangePasswordModal';
import { nocWebSocket } from './services/websocket';
import { useSyncStore } from './store/useSyncStore';
import './App.css';
import logoCb from './assets/logo-cb.png';



// Reports panel basic placeholder
const ReportsPlaceholder = () => (
  <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', backgroundColor: 'var(--bg-primary)', minHeight: '100vh' }}>
    <div>
      <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
        <FileText size={24} style={{ color: 'var(--accent-cyan)' }} />
        <h1 style={{ fontSize: '1.8rem', fontWeight: 700 }}>Centro de Reportes</h1>
      </div>
      <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>
        Generación de archivos consolidados en formatos PDF, Excel y CSV.
      </p>
    </div>

    <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
      <h2 style={{ fontSize: '1.1rem', fontWeight: 600 }}>Reportes Disponibles</h2>
      <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>Elige un asesor o sucursal y el rango de fechas para exportar la actividad.</p>
      
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))', gap: '1rem', marginTop: '0.5rem' }}>
        <button style={{ padding: '1rem', background: 'var(--bg-secondary)', border: '1px solid var(--border-color)', borderRadius: 'var(--border-radius-sm)', color: '#fff', textAlign: 'left', cursor: 'pointer', display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
          <strong>Cobranza Diaria</strong>
          <span style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Exportar visitas y cobros registrados hoy (Excel)</span>
        </button>
        <button style={{ padding: '1rem', background: 'var(--bg-secondary)', border: '1px solid var(--border-color)', borderRadius: 'var(--border-radius-sm)', color: '#fff', textAlign: 'left', cursor: 'pointer', display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
          <strong>Mora por Agencia</strong>
          <span style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Lista de créditos en mora de Satipo/Atalaya (PDF)</span>
        </button>
        <button style={{ padding: '1rem', background: 'var(--bg-secondary)', border: '1px solid var(--border-color)', borderRadius: 'var(--border-radius-sm)', color: '#fff', textAlign: 'left', cursor: 'pointer', display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
          <strong>Rendimiento de Asesor</strong>
          <span style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Porcentaje de efectividad en campo (CSV)</span>
        </button>
      </div>
    </div>
  </div>
);

function App() {
  const [activeTab, setActiveTab] = useState('/');
  const currentUser = getUser();
  const [showChangePassword, setShowChangePassword] = useState(false);

  // Initialize WebSocket connection and fetch real metrics on mount
  useEffect(() => {
    nocWebSocket.connect();

    const fetchMetrics = async () => {
      try {
        const res = await fetch(`${API_BASE_URL}/sync/metrics`);
        if (res.ok) {
          const data = await res.json();
          useSyncStore.getState().setInitialData(data);
        }
      } catch (err) {
        console.error('Error cargando métricas reales:', err);
      }
    };

    fetchMetrics();

    return () => {
      nocWebSocket.disconnect();
    };
  }, []);

  return (
    <Router>
      <div style={{ display: 'flex', minHeight: '100vh', width: '100vw', backgroundColor: 'var(--bg-primary)' }}>
        
        {/* Sidebar */}
        <aside style={{
          width: 'var(--sidebar-width)',
          backgroundColor: 'var(--bg-secondary)',
          borderRight: '1px solid var(--border-color)',
          display: 'flex',
          flexDirection: 'column',
          justifyContent: 'space-between',
          padding: '1.5rem 1rem',
          flexShrink: 0
        }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: '2rem' }}>
            {/* Logo area */}
            <div style={{ display: 'flex', alignItems: 'center', gap: '0.75rem', paddingLeft: '0.25rem' }}>
              <img 
                src={logoCb} 
                alt="Logo Cooperativa CB" 
                style={{ 
                  width: '36px', 
                  height: '36px', 
                  objectFit: 'contain',
                  borderRadius: '6px',
                  boxShadow: '0 0 10px rgba(6, 182, 212, 0.25)'
                }} 
              />
              <div>
                <div style={{ fontSize: '0.95rem', fontWeight: 700, color: 'var(--text-primary)', letterSpacing: '0.05em' }}>COOPERATIVA CB</div>
                <div style={{ fontSize: '0.65rem', color: 'var(--accent-cyan)', fontWeight: 600 }}>OPERATIONS NOC</div>
              </div>
            </div>

            {/* Navigation links */}
            <nav style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
              <Link 
                to="/" 
                onClick={() => setActiveTab('/')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/' ? 600 : 500
                }}
              >
                <Activity size={18} />
                <span>Dashboard NOC</span>
              </Link>

              <Link 
                to="/map" 
                onClick={() => setActiveTab('/map')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/map' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/map' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/map' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/map' ? 600 : 500
                }}
              >
                <Compass size={18} />
                <span>Mapa GPS</span>
              </Link>

              <Link 
                to="/sedes" 
                onClick={() => setActiveTab('/sedes')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/sedes' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/sedes' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/sedes' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/sedes' ? 600 : 500
                }}
              >
                <Building2 size={18} />
                <span>Sedes</span>
              </Link>

              <Link 
                to="/data-ugel" 
                onClick={() => setActiveTab('/data-ugel')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/data-ugel' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/data-ugel' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/data-ugel' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/data-ugel' ? 600 : 500
                }}
              >
                <Database size={18} />
                <span>Base UGEL</span>
              </Link>

              <Link 
                to="/admin" 
                onClick={() => setActiveTab('/admin')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/admin' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/admin' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/admin' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/admin' ? 600 : 500
                }}
              >
                <Settings size={18} />
                <span>Usuarios</span>
              </Link>

              <Link 
                to="/comunicados" 
                onClick={() => setActiveTab('/comunicados')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/comunicados' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/comunicados' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/comunicados' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/comunicados' ? 600 : 500
                }}
              >
                <Megaphone size={18} />
                <span>Comunicados</span>
              </Link>

              <Link 
                to="/versions" 
                onClick={() => setActiveTab('/versions')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/versions' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/versions' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/versions' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/versions' ? 600 : 500
                }}
              >
                <Download size={18} />
                <span>Actualizar App</span>
              </Link>

              <Link 
                to="/reports" 
                onClick={() => setActiveTab('/reports')}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.75rem',
                  padding: '0.75rem 1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: activeTab === '/reports' ? 'var(--bg-tertiary)' : 'transparent',
                  color: activeTab === '/reports' ? 'var(--text-primary)' : 'var(--text-secondary)',
                  borderLeft: activeTab === '/reports' ? '3px solid var(--accent-cyan)' : '3px solid transparent',
                  fontWeight: activeTab === '/reports' ? 600 : 500
                }}
              >
                <FileText size={18} />
                <span>Reportes</span>
              </Link>
            </nav>
          </div>

          {/* Footer Area */}
          <div style={{ display: 'flex', flexDirection: 'column', gap: '0.75rem', borderTop: '1px solid var(--border-color)', paddingTop: '1rem' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '0.5rem' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', fontSize: '0.75rem', color: 'var(--text-secondary)', minWidth: 0 }}>
                <Shield size={12} style={{ flexShrink: 0 }} />
                <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                  {currentUser?.nombre_completo || currentUser?.username} ({currentUser?.role})
                </span>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '0.6rem', flexShrink: 0 }}>
              <button
                onClick={() => setShowChangePassword(true)}
                title="Cambiar mi contraseña"
                style={{ background: 'none', border: 'none', color: 'var(--accent-cyan)', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '0.2rem', fontSize: '0.7rem' }}
              >
                <KeyRound size={12} /> Clave
              </button>
              <button
                onClick={logout}
                title="Cerrar sesión"
                style={{ background: 'none', border: 'none', color: 'var(--color-offline)', cursor: 'pointer', display: 'flex', alignItems: 'center', gap: '0.2rem', fontSize: '0.7rem', flexShrink: 0 }}
              >
                <LogOut size={12} /> Salir
              </button>
              </div>
            </div>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <span style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>v1.0.0 (Vite + TS)</span>
              <button 
                onClick={() => nocWebSocket.connect()} 
                style={{ 
                  background: 'none', 
                  border: 'none', 
                  color: 'var(--accent-cyan)', 
                  cursor: 'pointer',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '0.2rem',
                  fontSize: '0.7rem' 
                }}
              >
                <RefreshCw size={10} /> Reconectar
              </button>
            </div>
          </div>
        </aside>

        {/* Content Container */}
        <main style={{ flexGrow: 1, overflowY: 'auto', minWidth: 0 }}>
          <Routes>
            <Route path="/" element={<NocMonitor />} />
            <Route path="/map" element={<GpsMap />} />
            <Route path="/sedes" element={<SedesManagement />} />
            <Route path="/data-ugel" element={<DataUgelManagement />} />
            <Route path="/admin" element={<UsersManagement />} />
            <Route path="/comunicados" element={<ComunicadosManagement />} />
            <Route path="/versions" element={<VersionsManagement />} />
            <Route path="/reports" element={<ReportsPlaceholder />} />
          </Routes>
        </main>

      </div>
      {showChangePassword && <ChangePasswordModal onClose={() => setShowChangePassword(false)} />}
    </Router>
  );
}

export default App;
