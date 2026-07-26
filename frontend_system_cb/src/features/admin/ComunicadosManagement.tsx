import React, { useEffect, useState } from 'react';
import { Megaphone, Plus, Trash2, CheckCircle2, XCircle } from 'lucide-react';

interface Comunicado {
  id: number;
  titulo: string;
  mensaje: string;
  activo: boolean;
  created_at: string;
  read_count: number;
}

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

const ComunicadosManagement: React.FC = () => {
  const [comunicados, setComunicados] = useState<Comunicado[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Form states
  const [titulo, setTitulo] = useState('');
  const [mensaje, setMensaje] = useState('');
  const [activo, setActivo] = useState(true);
  const [isSubmitting, setIsSubmitting] = useState(false);

  const fetchComunicados = async () => {
    setLoading(true);
    try {
      const res = await fetch(`${API_BASE_URL}/comunicados`);
      if (res.ok) {
        const data = await res.json();
        setComunicados(data);
        setError(null);
      } else {
        setError('Error al cargar comunicados desde el servidor.');
      }
    } catch (err) {
      console.error(err);
      setError('Error de conexión con el backend.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchComunicados();
  }, []);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!titulo.trim() || !mensaje.trim()) return;

    setIsSubmitting(true);
    try {
      const res = await fetch(`${API_BASE_URL}/comunicados`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ titulo, mensaje, activo }),
      });

      if (res.ok) {
        setTitulo('');
        setMensaje('');
        setActivo(true);
        // Refresh list
        await fetchComunicados();
      } else {
        alert('No se pudo crear el comunicado.');
      }
    } catch (err) {
      console.error(err);
      alert('Error de conexión al crear comunicado.');
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleToggleActivo = async (id: number, currentActivo: boolean) => {
    try {
      const res = await fetch(`${API_BASE_URL}/comunicados/${id}/activar?activo=${!currentActivo}`, {
        method: 'PUT',
      });

      if (res.ok) {
        await fetchComunicados();
      } else {
        alert('No se pudo cambiar el estado del comunicado.');
      }
    } catch (err) {
      console.error(err);
      alert('Error de conexión.');
    }
  };

  const handleDelete = async (id: number) => {
    if (!window.confirm('¿Estás seguro de que deseas eliminar este comunicado?')) return;

    try {
      const res = await fetch(`${API_BASE_URL}/comunicados/${id}`, {
        method: 'DELETE',
      });

      if (res.ok) {
        await fetchComunicados();
      } else {
        alert('No se pudo eliminar el comunicado.');
      }
    } catch (err) {
      console.error(err);
      alert('Error de conexión.');
    }
  };

  return (
    <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', backgroundColor: 'var(--bg-primary)', minHeight: '100vh' }}>
      <div>
        <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
          <Megaphone size={24} style={{ color: 'var(--accent-cyan)' }} />
          <h1 style={{ fontSize: '1.8rem', fontWeight: 700 }}>Gestión de Comunicados</h1>
        </div>
        <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>
          Administra avisos globales para los asesores. Aparecerán obligatoriamente como modal al iniciar sesión en el celular.
        </p>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr', gap: '1.5rem', alignItems: 'start' }}>
        {/* Creation Form Card */}
        <div className="glass-card" style={{ padding: '1.25rem' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 600, marginBottom: '1rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Plus size={18} style={{ color: 'var(--accent-cyan)' }} />
            <span>Nuevo Comunicado</span>
          </h2>
          <form onSubmit={handleCreate} style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
              <label htmlFor="titulo-com" style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)' }}>Título del Comunicado</label>
              <input
                id="titulo-com"
                type="text"
                placeholder="Ej: Nueva versión disponible v1.1.0"
                value={titulo}
                onChange={(e) => setTitulo(e.target.value)}
                style={{ padding: '0.6rem 0.8rem', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)', background: 'var(--bg-secondary)', color: '#fff', fontSize: '0.85rem' }}
                required
              />
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
              <label htmlFor="mensaje-com" style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)' }}>Contenido del Mensaje</label>
              <textarea
                id="mensaje-com"
                rows={5}
                placeholder="Escribe el comunicado detallado aquí..."
                value={mensaje}
                onChange={(e) => setMensaje(e.target.value)}
                style={{ padding: '0.6rem 0.8rem', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)', background: 'var(--bg-secondary)', color: '#fff', fontSize: '0.85rem', resize: 'vertical' }}
                required
              />
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
              <input
                id="activo-com"
                type="checkbox"
                checked={activo}
                onChange={(e) => setActivo(e.target.checked)}
                style={{ width: '16px', height: '16px', accentColor: 'var(--accent-cyan)', cursor: 'pointer' }}
              />
              <label htmlFor="activo-com" style={{ fontSize: '0.8rem', fontWeight: 600, cursor: 'pointer' }}>Activar de inmediato</label>
            </div>

            <button
              type="submit"
              disabled={isSubmitting}
              style={{
                marginTop: '0.5rem',
                padding: '0.75rem',
                background: 'var(--accent-cyan)',
                color: 'var(--bg-primary)',
                border: 'none',
                borderRadius: 'var(--border-radius-sm)',
                fontWeight: 700,
                fontSize: '0.85rem',
                cursor: 'pointer',
                opacity: isSubmitting ? 0.6 : 1,
              }}
            >
              {isSubmitting ? 'Guardando...' : 'CREAR COMUNICADO'}
            </button>
          </form>
        </div>

        {/* List Card */}
        <div className="glass-card" style={{ padding: '1.25rem', minHeight: '350px' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 600, marginBottom: '1rem' }}>Historial de Comunicados</h2>

          {error && (
            <div style={{ padding: '0.75rem', backgroundColor: 'rgba(239, 68, 68, 0.1)', border: '1px solid rgba(239, 68, 68, 0.2)', borderRadius: 'var(--border-radius-sm)', color: '#f87171', fontSize: '0.8rem', marginBottom: '1rem' }}>
              {error}
            </div>
          )}

          {loading ? (
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>Cargando comunicados...</p>
          ) : comunicados.length === 0 ? (
            <p style={{ color: 'var(--text-muted)', fontSize: '0.85rem', textAlign: 'center', marginTop: '3rem' }}>
              No se han creado comunicados todavía.
            </p>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.75rem' }}>
              {comunicados.map((com) => (
                <div
                  key={com.id}
                  style={{
                    padding: '1rem',
                    backgroundColor: 'var(--bg-secondary)',
                    borderRadius: 'var(--border-radius-sm)',
                    border: '1px solid var(--border-color)',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: '0.5rem',
                  }}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'start', gap: '1rem' }}>
                    <div>
                      <h3 style={{ fontSize: '0.95rem', fontWeight: 700, color: '#fff' }}>{com.titulo}</h3>
                      <span style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>
                        Creado: {new Date(com.created_at).toLocaleString()}
                      </span>
                    </div>

                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                      <button
                        onClick={() => handleToggleActivo(com.id, com.activo)}
                        style={{
                          background: 'none',
                          border: 'none',
                          cursor: 'pointer',
                          display: 'flex',
                          alignItems: 'center',
                          gap: '0.25rem',
                          fontSize: '0.75rem',
                          color: com.activo ? 'var(--accent-green)' : 'var(--text-muted)',
                        }}
                        title={com.activo ? 'Desactivar comunicado' : 'Activar comunicado (desactivará los demás)'}
                      >
                        {com.activo ? <CheckCircle2 size={16} /> : <XCircle size={16} />}
                        <span>{com.activo ? 'Activo' : 'Inactivo'}</span>
                      </button>

                      <button
                        onClick={() => handleDelete(com.id)}
                        style={{
                          background: 'none',
                          border: 'none',
                          cursor: 'pointer',
                          color: '#f87171',
                          padding: '0.25rem',
                          display: 'flex',
                          alignItems: 'center',
                        }}
                        title="Eliminar comunicado"
                      >
                        <Trash2 size={15} />
                      </button>
                    </div>
                  </div>

                  <p style={{ color: 'var(--text-secondary)', fontSize: '0.8rem', lineHeight: '1.4', whiteSpace: 'pre-wrap' }}>
                    {com.mensaje}
                  </p>

                  <div style={{ borderTop: '1px solid rgba(255,255,255,0.05)', paddingTop: '0.5rem', marginTop: '0.25rem', display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.7rem' }}>
                    <span style={{ color: 'var(--accent-cyan)', fontWeight: 600 }}>
                      Leído por: {com.read_count} asesor(es)
                    </span>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default ComunicadosManagement;
