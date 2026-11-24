import { useEffect, useState } from 'react';
import type { FormEvent } from 'react';
import { X, KeyRound } from 'lucide-react';
import { API_BASE_URL } from '../../services/auth';
import { overlayStyle, modalStyle, inputStyle, labelStyle, primaryBtn, secondaryBtn } from '../admin/EditUserModal';

interface Props {
  onClose: () => void;
}

/** Cambio de contraseña del usuario que tiene la sesión abierta en el panel. */
export const ChangePasswordModal = ({ onClose }: Props) => {
  const [actual, setActual] = useState('');
  const [nueva, setNueva] = useState('');
  const [repetir, setRepetir] = useState('');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [ok, setOk] = useState(false);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape') onClose(); };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    if (nueva.length < 6) {
      setError('La nueva contraseña debe tener al menos 6 caracteres.');
      return;
    }
    if (nueva !== repetir) {
      setError('Las contraseñas nuevas no coinciden.');
      return;
    }
    setSaving(true);
    try {
      const res = await fetch(`${API_BASE_URL}/auth/me/password`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ password_actual: actual, password_nueva: nueva }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) throw new Error(data.detail || 'No se pudo cambiar la contraseña.');
      setOk(true);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'No se pudo cambiar la contraseña.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={overlayStyle} onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}>
      <form style={modalStyle} onSubmit={handleSubmit}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '0.4rem' }}>
            <KeyRound size={18} style={{ color: 'var(--accent-cyan)' }} /> Cambiar mi contraseña
          </h2>
          <button type="button" onClick={onClose} style={{ background: 'none', border: 'none', color: 'var(--text-secondary)', cursor: 'pointer' }} aria-label="Cerrar">
            <X size={18} />
          </button>
        </div>

        {ok ? (
          <>
            <div style={{ padding: '0.7rem 0.9rem', background: 'rgba(34, 197, 94, 0.1)', border: '1px solid rgba(34, 197, 94, 0.3)', borderRadius: 'var(--border-radius-sm)', color: '#4ade80', fontSize: '0.85rem' }}>
              Contraseña actualizada. Úsala la próxima vez que inicies sesión.
            </div>
            <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
              <button type="button" style={primaryBtn} onClick={onClose}>Listo</button>
            </div>
          </>
        ) : (
          <>
            <label style={labelStyle}>
              Contraseña actual
              <input type="password" style={inputStyle} value={actual} onChange={(e) => setActual(e.target.value)} autoComplete="current-password" required />
            </label>
            <label style={labelStyle}>
              Nueva contraseña
              <input type="password" style={inputStyle} value={nueva} onChange={(e) => setNueva(e.target.value)} autoComplete="new-password" required />
            </label>
            <label style={labelStyle}>
              Repetir nueva contraseña
              <input type="password" style={inputStyle} value={repetir} onChange={(e) => setRepetir(e.target.value)} autoComplete="new-password" required />
            </label>

            {error && (
              <div style={{ padding: '0.6rem 0.8rem', background: 'rgba(239, 68, 68, 0.1)', border: '1px solid rgba(239, 68, 68, 0.3)', borderRadius: 'var(--border-radius-sm)', color: '#f87171', fontSize: '0.8rem' }}>
                {error}
              </div>
            )}

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '0.5rem', flexWrap: 'wrap' }}>
              <button type="button" style={secondaryBtn} onClick={onClose}>Cancelar</button>
              <button type="submit" style={{ ...primaryBtn, opacity: saving ? 0.6 : 1 }} disabled={saving}>
                {saving ? 'Guardando...' : 'Cambiar contraseña'}
              </button>
            </div>
          </>
        )}
      </form>
    </div>
  );
};

export default ChangePasswordModal;
