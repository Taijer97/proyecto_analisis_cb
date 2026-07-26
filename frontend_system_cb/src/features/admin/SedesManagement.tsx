import { useEffect, useState } from 'react';
import { Building2, Plus, Trash2, Pencil, RefreshCw, CheckCircle2, AlertCircle, X, Tag } from 'lucide-react';

export interface SedeData {
  id: number;
  nombre: string;
  etiqueta: string;
  created_at?: string;
}

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

export const SedesManagement = () => {
  const [sedes, setSedes] = useState<SedeData[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);
  const [successMsg, setSuccessMsg] = useState<string | null>(null);

  // Modal State
  const [isModalOpen, setIsModalOpen] = useState<boolean>(false);
  const [editingSede, setEditingSede] = useState<SedeData | null>(null);
  const [nombre, setNombre] = useState<string>('');
  const [etiqueta, setEtiqueta] = useState<string>('');
  const [isSubmitting, setIsSubmitting] = useState<boolean>(false);
  const [modalError, setModalError] = useState<string | null>(null);

  const fetchSedes = async () => {
    setLoading(true);
    setError(null);
    try {
      const response = await fetch(`${API_BASE_URL}/sedes`);
      if (!response.ok) {
        throw new Error(`Error ${response.status}: ${response.statusText}`);
      }
      const data = await response.json();
      setSedes(data);
    } catch (err: any) {
      setError(err.message || 'No se pudo cargar la lista de sedes.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchSedes();
  }, []);

  const handleOpenCreateModal = () => {
    setEditingSede(null);
    setNombre('');
    setEtiqueta('');
    setModalError(null);
    setIsModalOpen(true);
  };

  const handleOpenEditModal = (item: SedeData) => {
    setEditingSede(item);
    setNombre(item.nombre);
    setEtiqueta(item.etiqueta);
    setModalError(null);
    setIsModalOpen(true);
  };

  const handleSaveSede = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!nombre.trim() || !etiqueta.trim()) {
      setModalError('Por favor completa el nombre y la etiqueta de la sede.');
      return;
    }

    setIsSubmitting(true);
    setModalError(null);

    const isEdit = !!editingSede;
    const url = isEdit ? `${API_BASE_URL}/sedes/${editingSede.id}` : `${API_BASE_URL}/sedes`;
    const method = isEdit ? 'PUT' : 'POST';

    try {
      const response = await fetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          nombre: nombre.trim(),
          etiqueta: etiqueta.trim().toUpperCase(),
        }),
      });

      const resData = await response.json();
      if (!response.ok) {
        throw new Error(resData.detail || 'Error al procesar la sede.');
      }

      setSuccessMsg(
        isEdit
          ? `Sede #${resData.id} actualizada correctamente (${resData.nombre} - ${resData.etiqueta}).`
          : `Sede '${resData.nombre}' registrada correctamente con etiqueta ${resData.etiqueta}.`
      );
      setNombre('');
      setEtiqueta('');
      setEditingSede(null);
      setIsModalOpen(false);
      fetchSedes();
      
      setTimeout(() => setSuccessMsg(null), 4000);
    } catch (err: any) {
      setModalError(err.message || 'Falló la operación con la sede.');
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleDeleteSede = async (id: number, nombreSede: string) => {
    if (!confirm(`¿Estás seguro de eliminar la sede '${nombreSede}'?`)) return;

    try {
      const response = await fetch(`${API_BASE_URL}/sedes/${id}`, {
        method: 'DELETE',
      });
      const resData = await response.json();
      if (!response.ok) {
        throw new Error(resData.detail || 'Error al eliminar la sede.');
      }

      setSuccessMsg(`Sede '${nombreSede}' eliminada con éxito.`);
      fetchSedes();
      setTimeout(() => setSuccessMsg(null), 4000);
    } catch (err: any) {
      setError(err.message || 'No se pudo eliminar la sede.');
    }
  };

  return (
    <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', backgroundColor: 'var(--bg-primary)', minHeight: '100vh' }}>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '1rem' }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Building2 size={26} style={{ color: 'var(--accent-cyan)' }} />
            <h1 style={{ fontSize: '1.8rem', fontWeight: 700 }}>Directorio de Sedes Operativas</h1>
          </div>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem', marginTop: '0.2rem' }}>
            Configuración centralizada de sedes, edición de etiquetas y gestión de acuerdos/convenios.
          </p>
        </div>

        <div style={{ display: 'flex', gap: '0.8rem' }}>
          <button
            onClick={fetchSedes}
            disabled={loading}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '0.5rem',
              padding: '0.6rem 1.2rem',
              borderRadius: 'var(--border-radius-sm)',
              border: '1px solid var(--border-color)',
              background: 'var(--bg-secondary)',
              color: 'var(--text-primary)',
              cursor: loading ? 'not-allowed' : 'pointer',
              fontSize: '0.85rem',
              fontWeight: 600,
            }}
          >
            <RefreshCw size={16} className={loading ? 'spin' : ''} style={{ color: 'var(--accent-cyan)' }} />
            Actualizar
          </button>

          <button
            onClick={handleOpenCreateModal}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '0.5rem',
              padding: '0.6rem 1.2rem',
              borderRadius: 'var(--border-radius-sm)',
              border: 'none',
              background: 'linear-gradient(135deg, var(--accent-cyan) 0%, var(--accent-blue) 100%)',
              color: '#fff',
              cursor: 'pointer',
              fontSize: '0.85rem',
              fontWeight: 600,
              boxShadow: '0 4px 14px rgba(6, 182, 212, 0.25)',
            }}
          >
            <Plus size={18} />
            Nueva Sede
          </button>
        </div>
      </div>

      {/* Alerts */}
      {successMsg && (
        <div style={{ padding: '0.8rem 1rem', background: 'rgba(34, 197, 94, 0.1)', border: '1px solid rgba(34, 197, 94, 0.3)', borderRadius: 'var(--border-radius-sm)', color: '#4ade80', fontSize: '0.85rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
          <CheckCircle2 size={16} />
          {successMsg}
        </div>
      )}

      {error && (
        <div style={{ padding: '0.8rem 1rem', background: 'rgba(239, 68, 68, 0.1)', border: '1px solid rgba(239, 68, 68, 0.3)', borderRadius: 'var(--border-radius-sm)', color: '#f87171', fontSize: '0.85rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
          <AlertCircle size={16} />
          {error}
        </div>
      )}

      {/* Sedes Table Card */}
      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 600 }}>Sedes Registradas</h2>
          <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
            Total: <strong>{sedes.length}</strong> sedes
          </span>
        </div>

        <div className="table-container">
          <table>
            <thead>
              <tr>
                <th style={{ width: '80px' }}>ID</th>
                <th>NOMBRE DE SEDE</th>
                <th>ETIQUETA</th>
                <th>FECHA DE CREACIÓN</th>
                <th style={{ textAlign: 'center', width: '130px' }}>ACCIONES</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={5} style={{ textAlign: 'center', padding: '2rem', color: 'var(--text-secondary)' }}>
                    Cargando sedes...
                  </td>
                </tr>
              ) : sedes.length === 0 ? (
                <tr>
                  <td colSpan={5} style={{ textAlign: 'center', padding: '2rem', color: 'var(--text-secondary)' }}>
                    No hay sedes registradas. Haz clic en "Nueva Sede" para agregar una.
                  </td>
                </tr>
              ) : (
                sedes.map((item) => (
                  <tr key={item.id}>
                    <td style={{ fontWeight: 700, fontFamily: 'monospace', color: 'var(--accent-cyan)' }}>
                      #{item.id}
                    </td>
                    <td>
                      <div style={{ fontWeight: 600, color: 'var(--text-primary)', fontSize: '0.95rem' }}>
                        {item.nombre}
                      </div>
                    </td>
                    <td>
                      <span
                        style={{
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: '0.3rem',
                          padding: '0.25rem 0.75rem',
                          borderRadius: '8px',
                          fontSize: '0.8rem',
                          fontWeight: 800,
                          letterSpacing: '0.08em',
                          fontFamily: 'monospace',
                          background: 'rgba(6, 182, 212, 0.12)',
                          color: '#22d3ee',
                          border: '1px solid rgba(6, 182, 212, 0.3)',
                        }}
                      >
                        <Tag size={12} />
                        {item.etiqueta.toUpperCase()}
                      </span>
                    </td>
                    <td style={{ fontSize: '0.82rem', color: 'var(--text-secondary)' }}>
                      {item.created_at ? new Date(item.created_at).toLocaleString('es-PE', { dateStyle: 'medium', timeStyle: 'short' }) : '—'}
                    </td>
                    <td style={{ textAlign: 'center' }}>
                      <div style={{ display: 'flex', justifyContent: 'center', gap: '0.5rem' }}>
                        <button
                          onClick={() => handleOpenEditModal(item)}
                          title="Editar Sede"
                          style={{
                            background: 'rgba(6, 182, 212, 0.1)',
                            border: '1px solid rgba(6, 182, 212, 0.3)',
                            color: 'var(--accent-cyan)',
                            padding: '0.4rem',
                            borderRadius: '6px',
                            cursor: 'pointer',
                            display: 'inline-flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            transition: 'var(--transition-fast)',
                          }}
                        >
                          <Pencil size={16} />
                        </button>

                        <button
                          onClick={() => handleDeleteSede(item.id, item.nombre)}
                          title="Eliminar Sede"
                          style={{
                            background: 'rgba(239, 68, 68, 0.1)',
                            border: '1px solid rgba(239, 68, 68, 0.3)',
                            color: '#f87171',
                            padding: '0.4rem',
                            borderRadius: '6px',
                            cursor: 'pointer',
                            display: 'inline-flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            transition: 'var(--transition-fast)',
                          }}
                        >
                          <Trash2 size={16} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Create / Edit Sede Modal */}
      {isModalOpen && (
        <div
          style={{
            position: 'fixed',
            inset: 0,
            backgroundColor: 'rgba(0, 0, 0, 0.75)',
            backdropFilter: 'blur(4px)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 1000,
            padding: '1rem',
          }}
        >
          <div
            style={{
              backgroundColor: '#202632',
              border: '1px solid var(--border-color)',
              borderRadius: 'var(--border-radius-md)',
              width: '100%',
              maxWidth: '440px',
              padding: '1.5rem',
              boxShadow: '0 20px 40px rgba(0,0,0,0.5)',
              display: 'flex',
              flexDirection: 'column',
              gap: '1.2rem',
            }}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                <Building2 size={20} style={{ color: 'var(--accent-cyan)' }} />
                <h3 style={{ fontSize: '1.2rem', fontWeight: 700 }}>
                  {editingSede ? `Editar Sede #${editingSede.id}` : 'Añadir Nueva Sede'}
                </h3>
              </div>
              <button
                onClick={() => setIsModalOpen(false)}
                style={{ background: 'transparent', border: 'none', color: 'var(--text-secondary)', cursor: 'pointer' }}
              >
                <X size={20} />
              </button>
            </div>

            {modalError && (
              <div style={{ padding: '0.6rem 0.8rem', background: 'rgba(239, 68, 68, 0.1)', border: '1px solid rgba(239, 68, 68, 0.3)', borderRadius: 'var(--border-radius-sm)', color: '#f87171', fontSize: '0.8rem' }}>
                {modalError}
              </div>
            )}

            <form onSubmit={handleSaveSede} style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
              <div>
                <label style={{ display: 'block', fontSize: '0.8rem', color: 'var(--text-secondary)', marginBottom: '0.4rem', fontWeight: 500 }}>
                  NOMBRE DE LA SEDE
                </label>
                <input
                  type="text"
                  placeholder="Ej: Atalaya, Pucallpa (Central), Satipo"
                  value={nombre}
                  onChange={(e) => setNombre(e.target.value)}
                  style={{
                    width: '100%',
                    padding: '0.65rem 0.8rem',
                    borderRadius: 'var(--border-radius-sm)',
                    border: '1px solid var(--border-color)',
                    background: 'var(--bg-secondary)',
                    color: 'var(--text-primary)',
                    fontSize: '0.85rem',
                    outline: 'none',
                  }}
                  required
                />
              </div>

              <div>
                <label style={{ display: 'block', fontSize: '0.8rem', color: 'var(--text-secondary)', marginBottom: '0.4rem', fontWeight: 500 }}>
                  ETIQUETA (100% MAYÚSCULAS)
                </label>
                <input
                  type="text"
                  placeholder="Ej: UGELAT, UGELPC, UGELST"
                  value={etiqueta}
                  onChange={(e) => setEtiqueta(e.target.value.toUpperCase())}
                  style={{
                    width: '100%',
                    padding: '0.65rem 0.8rem',
                    borderRadius: 'var(--border-radius-sm)',
                    border: '1px solid var(--border-color)',
                    background: 'var(--bg-secondary)',
                    color: 'var(--text-primary)',
                    fontSize: '0.85rem',
                    fontFamily: 'monospace',
                    fontWeight: 700,
                    outline: 'none',
                    letterSpacing: '0.05em',
                  }}
                  required
                />
                <span style={{ fontSize: '0.7rem', color: 'var(--text-secondary)', marginTop: '0.2rem', display: 'block' }}>
                  * La etiqueta se convertirá automáticamente a mayúsculas.
                </span>
              </div>

              <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '0.8rem', marginTop: '0.5rem' }}>
                <button
                  type="button"
                  onClick={() => setIsModalOpen(false)}
                  style={{
                    padding: '0.6rem 1.2rem',
                    borderRadius: 'var(--border-radius-sm)',
                    border: '1px solid var(--border-color)',
                    background: 'transparent',
                    color: 'var(--text-secondary)',
                    cursor: 'pointer',
                    fontSize: '0.85rem',
                  }}
                >
                  Cancelar
                </button>
                <button
                  type="submit"
                  disabled={isSubmitting}
                  style={{
                    padding: '0.6rem 1.4rem',
                    borderRadius: 'var(--border-radius-sm)',
                    border: 'none',
                    background: 'linear-gradient(135deg, var(--accent-cyan) 0%, var(--accent-blue) 100%)',
                    color: '#fff',
                    cursor: isSubmitting ? 'not-allowed' : 'pointer',
                    fontSize: '0.85rem',
                    fontWeight: 600,
                  }}
                >
                  {isSubmitting ? 'Guardando...' : editingSede ? 'Actualizar Sede' : 'Guardar Sede'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

export default SedesManagement;
