import React, { useState } from 'react';
import { useSyncStore, type Advisor, type LogItem } from '../../../store/useSyncStore';
import { 
  Wifi, 
  WifiOff, 
  Smartphone, 
  Battery, 
  MapPin, 
  Activity, 
  Clock, 
  CheckCircle2, 
  AlertTriangle, 
  Users, 
  FileText, 
  DollarSign, 
  Camera,
  Layers,
  Settings,
  ChevronRight
} from 'lucide-react';
import DevOpsHealth from './DevOpsHealth';

export const NocMonitor: React.FC = () => {
  const { isWsConnected, advisors, logs, queues, metrics } = useSyncStore();
  const [selectedAdvisorId, setSelectedAdvisorId] = useState<string | null>('1');

  const selectedAdvisor = advisors.find(a => a.id === selectedAdvisorId);

  // Status Badge Class helper
  const getStatusBadge = (status: Advisor['status']) => {
    switch (status) {
      case 'online':
        return { text: 'Online', class: 'dot-online', bg: 'rgba(16, 185, 129, 0.1)', color: '#10b981' };
      case 'offline':
        return { text: 'Offline', class: 'dot-offline', bg: 'rgba(239, 68, 68, 0.1)', color: '#ef4444' };
      case 'syncing':
        return { text: 'Sincronizando', class: 'dot-sync', bg: 'rgba(59, 130, 246, 0.1)', color: '#3b82f6' };
      case 'waiting':
        return { text: 'Esperando', class: 'dot-waiting', bg: 'rgba(245, 158, 11, 0.1)', color: '#f59e0b' };
    }
  };

  return (
    <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', width: '100%', minHeight: '100vh', backgroundColor: 'var(--bg-primary)' }}>
      {/* Upper NOC Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '1rem', borderBottom: '1px solid var(--border-color)', paddingBottom: '1rem' }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Activity size={24} style={{ color: 'var(--accent-cyan)' }} />
            <h1 style={{ fontSize: '1.8rem', fontWeight: 700, background: 'linear-gradient(90deg, #fff 0%, #a5b4fc 100%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
              Centro de Monitoreo de Operaciones (NOC)
            </h1>
          </div>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem', marginTop: '0.2rem' }}>
            Estado de sincronización de asesores, cola de dispositivos y métricas del sistema en tiempo real.
          </p>
        </div>

        {/* WS Badge */}
        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '0.75rem', padding: '0.5rem 1rem', borderRadius: '50px' }}>
          {isWsConnected ? (
            <>
              <span className="dot dot-online" style={{ marginRight: '5px' }}></span>
              <span style={{ fontSize: '0.8rem', color: 'var(--color-online)', fontWeight: 600 }}>WEB SOCKET CONECTADO</span>
              <Wifi size={16} style={{ color: 'var(--color-online)' }} />
            </>
          ) : (
            <>
              <span className="dot dot-offline" style={{ marginRight: '5px' }}></span>
              <span style={{ fontSize: '0.8rem', color: 'var(--color-offline)', fontWeight: 600 }}>WEB SOCKET DESCONECTADO</span>
              <WifiOff size={16} style={{ color: 'var(--color-offline)' }} />
            </>
          )}
        </div>
      </div>

      {/* Metrics Row */}
      <div className="dashboard-grid">
        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(6, 182, 212, 0.1)', color: 'var(--accent-cyan)' }}>
            <Users size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>CLIENTES</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{metrics.clientes.toLocaleString()}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(139, 92, 246, 0.1)', color: 'var(--accent-purple)' }}>
            <FileText size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>CRÉDITOS ACTIVOS</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{metrics.creditos.toLocaleString()}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(16, 185, 129, 0.1)', color: 'var(--color-online)' }}>
            <DollarSign size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>PAGOS HOY</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{metrics.pagos.toLocaleString()}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(245, 158, 11, 0.1)', color: 'var(--color-waiting)' }}>
            <MapPin size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>VISITAS</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{metrics.visitas.toLocaleString()}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(239, 68, 68, 0.1)', color: 'var(--color-offline)' }}>
            <Camera size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>FOTOGRAFÍAS</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{metrics.fotografias.toLocaleString()}</div>
          </div>
        </div>
      </div>

      {/* Main Grid: Advisors List & Details / Sync Queue */}
      <div style={{ display: 'grid', gridTemplateColumns: '1.6fr 1.4fr', gap: '1.5rem', flexWrap: 'wrap' }}>
        
        {/* Left Side: Advisor Monitor */}
        <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h2 style={{ fontSize: '1.1rem', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
              <Smartphone size={18} style={{ color: 'var(--accent-cyan)' }} />
              Monitor de Asesores en Campo
            </h2>
            <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
              Total: {advisors.length} conectados
            </span>
          </div>

          <div className="table-container">
            <table>
              <thead>
                <tr>
                  <th>Asesor</th>
                  <th>Región</th>
                  <th>Estado</th>
                  <th>Última Conexión</th>
                  <th></th>
                </tr>
              </thead>
              <tbody>
                {advisors.map(advisor => {
                  const badge = getStatusBadge(advisor.status);
                  const isSelected = selectedAdvisorId === advisor.id;
                  return (
                    <tr 
                      key={advisor.id} 
                      onClick={() => setSelectedAdvisorId(advisor.id)}
                      style={{ 
                        cursor: 'pointer',
                        backgroundColor: isSelected ? 'rgba(255,255,255,0.02)' : 'transparent',
                        borderLeft: isSelected ? '3px solid var(--accent-cyan)' : '3px solid transparent'
                      }}
                    >
                      <td style={{ fontWeight: 500 }}>{advisor.name}</td>
                      <td style={{ color: 'var(--text-secondary)' }}>{advisor.region}</td>
                      <td>
                        <div style={{ display: 'inline-flex', alignItems: 'center', gap: '0.5rem', padding: '0.2rem 0.5rem', borderRadius: '4px', background: badge.bg }}>
                          <span className={`dot ${badge.class}`}></span>
                          <span style={{ fontSize: '0.75rem', fontWeight: 600, color: badge.color }}>{badge.text}</span>
                        </div>
                      </td>
                      <td style={{ color: 'var(--text-muted)' }}>{advisor.lastSeen}</td>
                      <td>
                        <ChevronRight size={16} style={{ color: isSelected ? 'var(--accent-cyan)' : 'var(--text-muted)' }} />
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>

          {/* Details of Selected Advisor */}
          {selectedAdvisor && (
            <div style={{ marginTop: '0.5rem', padding: '1rem', borderRadius: 'var(--border-radius-sm)', background: 'var(--bg-secondary)', border: '1px solid var(--border-color)' }}>
              <h3 style={{ fontSize: '0.9rem', color: 'var(--text-primary)', marginBottom: '0.75rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                <Settings size={14} style={{ color: 'var(--accent-cyan)' }} />
                Detalles del Dispositivo: {selectedAdvisor.name}
              </h3>
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(130px, 1fr))', gap: '1rem' }}>
                <div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>MODELO</div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 500 }}>{selectedAdvisor.deviceModel}</div>
                </div>
                <div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>BATERÍA</div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 500, display: 'flex', alignItems: 'center', gap: '0.25rem' }}>
                    <Battery size={14} style={{ color: selectedAdvisor.battery > 30 ? 'var(--color-online)' : 'var(--color-offline)' }} />
                    {selectedAdvisor.battery}%
                  </div>
                </div>
                <div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>INTERNET</div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 500 }}>{selectedAdvisor.network}</div>
                </div>
                <div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>GPS</div>
                  <div style={{ fontSize: '0.8rem', color: selectedAdvisor.gpsActive ? 'var(--color-online)' : 'var(--color-offline)', fontWeight: 500 }}>
                    {selectedAdvisor.gpsActive ? '🟢 Activo' : '🔴 Inactivo'}
                  </div>
                </div>
                <div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>VERSIÓN APP</div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>{selectedAdvisor.appVersion}</div>
                </div>
              </div>
            </div>
          )}
        </div>

        {/* Right Side: Sync Queue Monitor */}
        <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Layers size={18} style={{ color: 'var(--accent-purple)' }} />
            Cola de Sincronización Móvil
          </h2>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '0.8rem' }}>
            {queues.map((q, idx) => {
              const total = q.pending + q.sent + q.waiting;
              const sentPercent = total > 0 ? (q.sent / total) * 100 : 0;
              const pendingPercent = total > 0 ? (q.pending / total) * 100 : 0;
              const waitingPercent = total > 0 ? (q.waiting / total) * 100 : 0;

              return (
                <div key={idx} style={{ padding: '1rem', background: 'var(--bg-secondary)', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '0.5rem' }}>
                    <div style={{ fontWeight: 600, fontSize: '0.85rem' }}>{q.device}</div>
                    <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Sync: {q.lastSync}</div>
                  </div>

                  {/* Multi-segmented Progress Bar */}
                  <div style={{ height: '6px', width: '100%', backgroundColor: 'rgba(255,255,255,0.05)', borderRadius: '3px', display: 'flex', overflow: 'hidden', marginBottom: '0.75rem' }}>
                    <div style={{ width: `${sentPercent}%`, backgroundColor: 'var(--color-online)' }}></div>
                    <div style={{ width: `${pendingPercent}%`, backgroundColor: 'var(--color-offline)' }}></div>
                    <div style={{ width: `${waitingPercent}%`, backgroundColor: 'var(--color-waiting)' }}></div>
                  </div>

                  {/* Labels */}
                  <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.25rem', color: 'var(--color-online)' }}>
                      <CheckCircle2 size={12} />
                      <span>{q.sent} Enviados</span>
                    </div>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.25rem', color: 'var(--color-offline)' }}>
                      <AlertTriangle size={12} />
                      <span>{q.pending} Pendientes</span>
                    </div>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.25rem', color: 'var(--color-waiting)' }}>
                      <Clock size={12} />
                      <span>{q.waiting} Esperando</span>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>

      </div>

      {/* DevOps Health and Logs Section */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr', gap: '1.5rem', flexWrap: 'wrap' }}>
        
        {/* Left: DevOps Status */}
        <DevOpsHealth />

        {/* Right: Live Logs terminal */}
        <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem', height: '270px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h2 style={{ fontSize: '1rem', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
              <Activity size={16} style={{ color: 'var(--accent-cyan)' }} />
              Bitácora de Eventos en Tiempo Real (Logs)
            </h2>
            <div style={{ display: 'flex', alignItems: 'center', gap: '0.25rem', fontSize: '0.7rem', color: 'var(--color-online)' }}>
              <span className="dot dot-online" style={{ width: '6px', height: '6px' }}></span>
              <span>ESCUCHANDO</span>
            </div>
          </div>

          <div style={{ 
            backgroundColor: '#070a13', 
            borderRadius: 'var(--border-radius-sm)', 
            padding: '1rem', 
            fontFamily: 'var(--font-mono)', 
            fontSize: '0.75rem', 
            flexGrow: 1, 
            overflowY: 'auto',
            border: '1px solid rgba(255,255,255,0.03)',
            display: 'flex',
            flexDirection: 'column',
            gap: '0.5rem'
          }}>
            {logs.map((log) => {
              const getLogColor = (type: LogItem['type']) => {
                switch (type) {
                  case 'success': return 'var(--color-online)';
                  case 'warning': return 'var(--color-waiting)';
                  case 'error': return 'var(--color-offline)';
                  default: return 'var(--text-secondary)';
                }
              };
              return (
                <div key={log.id} style={{ display: 'flex', gap: '0.75rem', borderBottom: '1px solid rgba(255,255,255,0.02)', paddingBottom: '0.25rem' }}>
                  <span style={{ color: 'var(--text-muted)', flexShrink: 0 }}>[{log.timestamp}]</span>
                  <span style={{ color: getLogColor(log.type) }}>{log.message}</span>
                </div>
              );
            })}
          </div>
        </div>

      </div>

    </div>
  );
};

export default NocMonitor;
