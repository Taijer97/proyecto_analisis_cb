import { useState } from 'react';
import type { CSSProperties, FormEvent } from 'react';
import { Lock, LogIn } from 'lucide-react';
import { login } from '../../services/auth';
import type { PanelUser } from '../../services/auth';
import logoCb from '../../assets/logo-cb.png';

interface Props {
  onLogin: (user: PanelUser) => void;
}

const inputStyle: CSSProperties = {
  width: '100%',
  padding: '0.75rem 1rem',
  background: 'var(--bg-tertiary)',
  border: '1px solid var(--border-color)',
  borderRadius: 'var(--border-radius-sm)',
  color: 'var(--text-primary)',
  fontSize: '0.9rem',
  outline: 'none',
  boxSizing: 'border-box',
};

export default function LoginScreen({ onLogin }: Props) {
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      const user = await login(username.trim(), password);
      onLogin(user);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'No se pudo iniciar sesión');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ minHeight: '100vh', width: '100vw', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'var(--bg-primary)', padding: '1rem', boxSizing: 'border-box' }}>
      <form
        onSubmit={handleSubmit}
        className="glass-card"
        style={{ width: '100%', maxWidth: '380px', display: 'flex', flexDirection: 'column', gap: '1rem' }}
      >
        <div style={{ display: 'flex', alignItems: 'center', gap: '0.75rem', marginBottom: '0.5rem' }}>
          <img src={logoCb} alt="Logo Cooperativa CB" style={{ width: '40px', height: '40px', objectFit: 'contain', borderRadius: '6px' }} />
          <div>
            <div style={{ fontSize: '1rem', fontWeight: 700, color: 'var(--text-primary)', letterSpacing: '0.05em' }}>COOPERATIVA CB</div>
            <div style={{ fontSize: '0.7rem', color: 'var(--accent-cyan)', fontWeight: 600 }}>PANEL ADMINISTRATIVO</div>
          </div>
        </div>

        <label style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
          Usuario o DNI
          <input style={inputStyle} value={username} onChange={(e) => setUsername(e.target.value)} autoComplete="username" autoFocus required />
        </label>

        <label style={{ display: 'flex', flexDirection: 'column', gap: '0.35rem', fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
          Contraseña
          <input style={inputStyle} type="password" value={password} onChange={(e) => setPassword(e.target.value)} autoComplete="current-password" required />
        </label>

        {error && (
          <div style={{ fontSize: '0.8rem', color: 'var(--color-offline)', background: 'rgba(239, 68, 68, 0.1)', padding: '0.6rem 0.75rem', borderRadius: 'var(--border-radius-sm)' }}>
            {error}
          </div>
        )}

        <button
          type="submit"
          disabled={loading}
          style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '0.5rem', padding: '0.8rem', background: 'var(--accent-cyan)', color: '#0b0f19', border: 'none', borderRadius: 'var(--border-radius-sm)', fontWeight: 700, cursor: loading ? 'wait' : 'pointer', opacity: loading ? 0.7 : 1 }}
        >
          {loading ? <Lock size={16} /> : <LogIn size={16} />}
          {loading ? 'Ingresando…' : 'Ingresar'}
        </button>
      </form>
    </div>
  );
}
