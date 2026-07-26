import React from 'react';
import { useSyncStore } from '../../../store/useSyncStore';
import { ShieldCheck, ShieldAlert, Cpu } from 'lucide-react';

export const DevOpsHealth: React.FC = () => {
  const { devops } = useSyncStore();

  const services = [
    { key: 'backend', name: 'FastAPI Backend', desc: 'Servicios API REST Core' },
    { key: 'mysql', name: 'MySQL Database', desc: 'Base de Datos Principal' },
    { key: 'redis', name: 'Redis Cache', desc: 'Sesiones & WebSocket Broker' },
    { key: 'websocket', name: 'WS Gateway', desc: 'Canales en Tiempo Real' },
    { key: 'sync', name: 'Sync Engine', desc: 'Motor de Sincronización' }
  ] as const;

  return (
    <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1.2rem', height: '270px', overflowY: 'auto' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h2 style={{ fontSize: '1rem', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
          <Cpu size={16} style={{ color: 'var(--accent-cyan)' }} />
          Infraestructura de Procesos (NOC DevOps)
        </h2>
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: '0.6rem' }}>
        {services.map((service) => {
          const isOk = devops[service.key];
          return (
            <div 
              key={service.key} 
              style={{ 
                display: 'flex', 
                justifyContent: 'space-between', 
                alignItems: 'center', 
                padding: '0.5rem 0.75rem', 
                background: 'var(--bg-secondary)', 
                borderRadius: 'var(--border-radius-sm)',
                border: '1px solid var(--border-color)'
              }}
            >
              <div>
                <div style={{ fontSize: '0.8rem', fontWeight: 600, color: 'var(--text-primary)' }}>
                  {service.name}
                </div>
                <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)' }}>
                  {service.desc}
                </div>
              </div>

              <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                <span style={{ fontSize: '0.7rem', fontWeight: 600, color: isOk ? 'var(--color-online)' : 'var(--color-offline)' }}>
                  {isOk ? 'ACTIVO' : 'CRÍTICO'}
                </span>
                {isOk ? (
                  <ShieldCheck size={16} style={{ color: 'var(--color-online)' }} />
                ) : (
                  <ShieldAlert size={16} style={{ color: 'var(--color-offline)' }} />
                )}
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
};

export default DevOpsHealth;
