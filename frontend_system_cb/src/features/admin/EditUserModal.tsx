import { useEffect, useState } from 'react';
import type { CSSProperties, FormEvent } from 'react';
import { X, Save, KeyRound } from 'lucide-react';
import { API_BASE_URL } from '../../services/auth';

export interface RoleOption {
  id: number;
  nombre: string;
}

export interface SedeOption {
  id: number;
  nombre: string;
  etiqueta: string;
}

export interface EditableUser {
  id: number;
  username: string;
  dni: string;
  nombre_completo: string;
  activo: boolean;
  sede_id?: number;
  sede?: SedeOption | string;
  role?: { id: number; nombre: string };
}

interface Props {
  user: EditableUser;
  roles: RoleOption[];
  sedes: SedeOption[];
  isAdmin: boolean;       // el editor es administrador
  isSelf: boolean;        // se está editando la propia cuenta
  onClose: () => void;
  onSaved: (msg: string) => void;
}

export const overlayStyle: CSSProperties = {
  position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.6)', display: 'flex',
  alignItems: 'center', justifyContent: 'center', zIndex: 1000, padding: '16px',
};

export const modalStyle: CSSProperties = {
  width: '100%', maxWidth: '480px', maxHeight: '90vh', overflowY: 'auto',
  background: 'var(--bg-secondary)', border: '1px solid var(--border-color)',
  borderRadius: 'var(--border-radius-sm)', padding: '1.25rem',
  display: 'flex', flexDirection: 'column', gap: '0.9rem', color: 'var(--text-primary)',
};

export const inputStyle: CSSProperties = {
  width: '100%', padding: '0.6rem 0.75rem', borderRadius: 'var(--border-radius-sm)',
  border: '1px solid var(--border-color)', background: 'var(--bg-primary)',
  color: 'var(--text-primary)', fontSize: '0.85rem', outline: 'none', boxSizing: 'border-box',
};

export const labelStyle: CSSProperties = {
  display: 'flex', flexDirection: 'column', gap: '0.3rem', fontSize: '0.75rem',
  color: 'var(--text-secondary)', fontWeight: 600,
};

export const primaryBtn: CSSProperties = {
  display: 'inline-flex', alignItems: 'center', gap: '0.4rem', padding: '0.6rem 1.1rem',
  borderRadius: 'var(--border-radius-sm)', border: 'none', background: 'var(--accent-cyan)',
  color: '#0b1220', fontWeight: 700, fontSize: '0.85rem', cursor: 'pointer',
};

export const secondaryBtn: CSSProperties = {
  padding: '0.6rem 1.1rem', borderRadius: 'var(--border-radius-sm)',
  border: '1px solid var(--border-color)', background: 'transparent',
  color: 'var(--text-primary)', fontSize: '0.85rem', cursor: 'pointer',
};

const optionStyle: CSSProperties = { background: '#202632', color: '#fff' };

export const EditUserModal = ({ user, roles, sedes, isAdmin, isSelf, onClose, onSaved }: Props) => {
  const sedeInicial = (user.sede && typeof user.sede === 'object') ? user.sede.id : user.sede_id;
  const [nombre, setNombre] = useState(user.nombre_completo);
  const [username, setUsername] = useState(user.username);
  const [dni, setDni] = useState(user.dni);
  const [roleId, setRoleId] = useState<number | ''>(user.role?.id ?? '');
  const [sedeId, setSedeId] = useState<number | ''>(sedeInicial ?? '');
  const [activo, setActivo] = useState(user.activo);
  const [password, setPassword] = useState('');
  const [password2, setPassword2] = useState('');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape') onClose(); };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);

  // Un supervisor no puede asignar el rol de administrador
  const rolesDisponibles = roles.filter((r) => isAdmin || r.nombre !== 'admin' || r.id === user.role?.id);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    if (password && password.length < 6) {
      setError('La contraseña debe tener al menos 6 caracteres.');
      return;
    }
    if (password !== password2) {
      setError('Las contraseñas no coinciden.');
      return;
    }

    // Solo se envían los campos que cambiaron
    const body: Record<string, unknown> = {};
    if (nombre.trim() !== user.nombre_completo) body.nombre_completo = nombre.trim();
    if (username.trim() !== user.username) body.username = username.trim();
    if (dni.trim() !== user.dni) body.dni = dni.trim();
    if (roleId !== '' && roleId !== user.role?.id) body.role_id = roleId;
    if (sedeId !== '' && sedeId !== sedeInicial) body.sede_id = sedeId;
    if (activo !== user.activo) body.activo = activo;
    if (password) body.password = password;

    if (Object.keys(body).length === 0) {
      onClose();
      return;
    }

    setSaving(true);
    try {
      const res = await fetch(`${API_BASE_URL}/auth/users/${user.id}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) {
        const detail = Array.isArray(data.detail) ? data.detail.map((d: { msg: string }) => d.msg).join(', ') : data.detail;
        throw new Error(detail || 'No se pudo guardar el usuario.');
      }
      onSaved(`Usuario '${data.nombre_completo || nombre}' actualizado${password ? ' (contraseña restablecida)' : ''}.`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'No se pudo guardar el usuario.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={overlayStyle} onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}>
      <form style={modalStyle} onSubmit={handleSubmit}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Editar usuario</h2>
          <button type="button" onClick={onClose} style={{ background: 'none', border: 'none', color: 'var(--text-secondary)', cursor: 'pointer' }} aria-label="Cerrar">
            <X size={18} />
          </button>
        </div>

        <label style={labelStyle}>
          Nombre completo
          <input style={inputStyle} value={nombre} onChange={(e) => setNombre(e.target.value)} required />
        </label>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(160px, 1fr))', gap: '0.75rem' }}>
          <label style={labelStyle}>
            Usuario
            <input style={inputStyle} value={username} onChange={(e) => setUsername(e.target.value)} required />
          </label>
          <label style={labelStyle}>
            DNI
            <input style={inputStyle} value={dni} onChange={(e) => setDni(e.target.value)} required inputMode="numeric" />
          </label>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(160px, 1fr))', gap: '0.75rem' }}>
          <label style={labelStyle}>
            Rol
            <select
              style={inputStyle}
              value={roleId}
              onChange={(e) => setRoleId(Number(e.target.value))}
              disabled={isSelf}
              title={isSelf ? 'No puedes cambiar tu propio rol' : undefined}
            >
              {roleId === '' && <option value="" style={optionStyle}>—</option>}
              {rolesDisponibles.map((r) => (
                <option key={r.id} value={r.id} style={optionStyle}>{r.nombre}</option>
              ))}
            </select>
          </label>
          <label style={labelStyle}>
            Sede
            <select style={inputStyle} value={sedeId} onChange={(e) => setSedeId(Number(e.target.value))}>
              {sedeId === '' && <option value="" style={optionStyle}>—</option>}
              {sedes.map((s) => (
                <option key={s.id} value={s.id} style={optionStyle}>{s.nombre} ({s.etiqueta})</option>
              ))}
            </select>
          </label>
        </div>

        <label style={{ ...labelStyle, flexDirection: 'row', alignItems: 'center', gap: '0.5rem', cursor: isSelf ? 'not-allowed' : 'pointer' }}>
          <input type="checkbox" checked={activo} onChange={(e) => setActivo(e.target.checked)} disabled={isSelf} />
          Usuario activo (puede iniciar sesión)
        </label>

        <div style={{ borderTop: '1px solid var(--border-color)', paddingTop: '0.9rem', display: 'flex', flexDirection: 'column', gap: '0.75rem' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.4rem', fontSize: '0.8rem', fontWeight: 700 }}>
            <KeyRound size={14} style={{ color: 'var(--accent-cyan)' }} /> Restablecer contraseña
            <span style={{ fontWeight: 400, color: 'var(--text-secondary)' }}>(déjalo vacío para no cambiarla)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(160px, 1fr))', gap: '0.75rem' }}>
            <label style={labelStyle}>
              Nueva contraseña
              <input type="password" style={inputStyle} value={password} onChange={(e) => setPassword(e.target.value)} autoComplete="new-password" />
            </label>
            <label style={labelStyle}>
              Repetir contraseña
              <input type="password" style={inputStyle} value={password2} onChange={(e) => setPassword2(e.target.value)} autoComplete="new-password" />
            </label>
          </div>
        </div>

        {error && (
          <div style={{ padding: '0.6rem 0.8rem', background: 'rgba(239, 68, 68, 0.1)', border: '1px solid rgba(239, 68, 68, 0.3)', borderRadius: 'var(--border-radius-sm)', color: '#f87171', fontSize: '0.8rem' }}>
            {error}
          </div>
        )}

        <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '0.5rem', flexWrap: 'wrap' }}>
          <button type="button" style={secondaryBtn} onClick={onClose}>Cancelar</button>
          <button type="submit" style={{ ...primaryBtn, opacity: saving ? 0.6 : 1 }} disabled={saving}>
            <Save size={14} /> {saving ? 'Guardando...' : 'Guardar cambios'}
          </button>
        </div>
      </form>
    </div>
  );
};

export default EditUserModal;
