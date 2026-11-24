import { useEffect, useState } from 'react';
import { Users, Smartphone, MapPin, RefreshCw, Shield, Search, ExternalLink, CheckCircle2, Building2, Tag, ShieldOff, AlertCircle, Pencil } from 'lucide-react';
import { useSyncStore } from '../../store/useSyncStore';
import { getUser } from '../../services/auth';
import EditUserModal from './EditUserModal';

interface RoleData {
  id: number;
  nombre: string;
  descripcion?: string;
}

interface SedeData {
  id: number;
  nombre: string;
  etiqueta: string;
}

interface UserData {
  id: number;
  username: string;
  dni: string;
  nombre_completo: string;
  sede_id?: number;
  sede?: SedeData | string;
  region?: string;
  activo: boolean;
  dispositivo?: string;
  dispositivo_id?: string;
  latitud_registro?: number;
  longitud_registro?: number;
  created_at?: string;
  role?: RoleData;
}

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

export const UsersManagement = () => {
  const [users, setUsers] = useState<UserData[]>([]);
  const [sedesOptions, setSedesOptions] = useState<SedeData[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);
  const [successMsg, setSuccessMsg] = useState<string | null>(null);
  const [searchTerm, setSearchTerm] = useState<string>('');
  const [selectedSedeFilter, setSelectedSedeFilter] = useState<string>('TODAS');
  const [selectedRoleFilter, setSelectedRoleFilter] = useState<string>('TODOS');
  const [actionUserId, setActionUserId] = useState<number | null>(null);
  const [rolesOptions, setRolesOptions] = useState<RoleData[]>([]);
  const [editingUser, setEditingUser] = useState<UserData | null>(null);
  const currentUser = getUser();
  const editorIsAdmin = currentUser?.role === 'admin';
  const { metrics } = useSyncStore();

  const fetchUsersAndSedes = async () => {
    setLoading(true);
    setError(null);
    try {
      const [resUsers, resSedes, resRoles] = await Promise.all([
        fetch(`${API_BASE_URL}/auth/users`),
        fetch(`${API_BASE_URL}/sedes`),
        fetch(`${API_BASE_URL}/auth/roles`)
      ]);

      if (!resUsers.ok) throw new Error('Error al cargar la lista de usuarios.');
      const dataUsers = await resUsers.json();
      setUsers(dataUsers);

      if (resSedes.ok) {
        const dataSedes = await resSedes.json();
        setSedesOptions(dataSedes);
      }

      if (resRoles.ok) {
        setRolesOptions(await resRoles.json());
      }
    } catch (err: any) {
      setError(err.message || 'No se pudo cargar la información del servidor.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchUsersAndSedes();
  }, []);

  const handleUnbindDevice = async (userId: number, userName: string) => {
    if (!confirm(`¿Estás seguro de desvincular el teléfono móvil de '${userName}'?\n\nEl usuario podrá vincular y registrar un nuevo teléfono inteligente la próxima vez que inicie sesión.`)) {
      return;
    }

    setActionUserId(userId);
    setError(null);
    try {
      const response = await fetch(`${API_BASE_URL}/auth/users/${userId}/device`, {
        method: 'DELETE',
      });
      const resData = await response.json();
      if (!response.ok) {
        throw new Error(resData.detail || 'Fallo al desvincular el dispositivo.');
      }

      setSuccessMsg(resData.message || `Dispositivo de '${userName}' desvinculado con éxito.`);
      fetchUsersAndSedes();
      setTimeout(() => setSuccessMsg(null), 5000);
    } catch (err: any) {
      setError(err.message || 'Error al intentar desvincular el equipo.');
    } finally {
      setActionUserId(null);
    }
  };

  const getSedeName = (u: UserData) => {
    if (u.sede && typeof u.sede === 'object') {
      return u.sede.nombre;
    }
    if (typeof u.sede === 'string') {
      return u.sede;
    }
    return 'Pucallpa (Central)';
  };

  const getSedeEtiqueta = (u: UserData) => {
    if (u.sede && typeof u.sede === 'object') {
      return u.sede.etiqueta;
    }
    return 'UGELPC';
  };

  const filteredUsers = users.filter((u) => {
    const term = searchTerm.toLowerCase();
    const userSedeName = getSedeName(u);
    const userSedeId = (u.sede && typeof u.sede === 'object') ? u.sede.id : u.sede_id;
    
    const matchesSearch = (
      u.nombre_completo.toLowerCase().includes(term) ||
      u.username.toLowerCase().includes(term) ||
      u.dni.toLowerCase().includes(term) ||
      userSedeName.toLowerCase().includes(term) ||
      (u.dispositivo && u.dispositivo.toLowerCase().includes(term)) ||
      (u.dispositivo_id && u.dispositivo_id.toLowerCase().includes(term))
    );

    const matchesSede = selectedSedeFilter === 'TODAS' || 
      userSedeId?.toString() === selectedSedeFilter ||
      userSedeName === selectedSedeFilter;

    const roleName = (u.role?.nombre || 'asesor').toLowerCase();
    const matchesRole = selectedRoleFilter === 'TODOS' ||
      (selectedRoleFilter === 'CLIENTES' && roleName === 'cliente') ||
      (selectedRoleFilter === 'STAFF' && roleName !== 'cliente');

    return matchesSearch && matchesSede && matchesRole;
  });

  const clientUsersCount = users.filter((u) => (u.role?.nombre || '').toLowerCase() === 'cliente').length;
  const staffUsersCount = users.length - clientUsersCount;

  const activeCount = users.filter((u) => u.activo).length;
  const devicesBoundCount = users.filter((u) => u.dispositivo_id || u.dispositivo).length;
  const gpsCount = users.filter((u) => u.latitud_registro != null && u.longitud_registro != null).length;

  return (
    <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', backgroundColor: 'var(--bg-primary)', minHeight: '100vh' }}>
      {/* Page Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '1rem' }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Users size={26} style={{ color: 'var(--accent-cyan)' }} />
            <h1 style={{ fontSize: '1.8rem', fontWeight: 700 }}>Gestión de Usuarios y Seguridad de Dispositivos</h1>
          </div>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem', marginTop: '0.2rem' }}>
            Auditoría de vinculación única de móviles (1 Usuario = 1 Móvil), asignación de sedes y desvinculación remota.
          </p>
        </div>

        <button
          onClick={fetchUsersAndSedes}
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
            transition: 'var(--transition-fast)',
          }}
        >
          <RefreshCw size={16} className={loading ? 'spin' : ''} style={{ color: 'var(--accent-cyan)' }} />
          Actualizar Lista
        </button>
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

      {/* Metric Cards */}
      <div className="dashboard-grid">
        <div className="glass-card" style={{ padding: '1.2rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', fontWeight: 500 }}>Total Registrados</div>
            <Users size={18} style={{ color: 'var(--accent-cyan)' }} />
          </div>
          <div style={{ fontSize: '1.8rem', fontWeight: 700, marginTop: '0.4rem' }}>{users.length}</div>
          <div style={{ fontSize: '0.75rem', color: 'var(--color-online)', marginTop: '0.2rem' }}>
            {activeCount} usuarios activos
          </div>
        </div>

        <div className="glass-card" style={{ padding: '1.2rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', fontWeight: 500 }}>Equipos Vinculados</div>
            <Smartphone size={18} style={{ color: '#a855f7' }} />
          </div>
          <div style={{ fontSize: '1.8rem', fontWeight: 700, marginTop: '0.4rem' }}>{devicesBoundCount}</div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '0.2rem' }}>
            Vinculación única activa
          </div>
        </div>

        <div className="glass-card" style={{ padding: '1.2rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', fontWeight: 500 }}>Registros con GPS</div>
            <MapPin size={18} style={{ color: 'var(--color-online)' }} />
          </div>
          <div style={{ fontSize: '1.8rem', fontWeight: 700, marginTop: '0.4rem' }}>{gpsCount}</div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '0.2rem' }}>
            Coordenadas georreferenciadas
          </div>
        </div>

        <div className="glass-card" style={{ padding: '1.2rem' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', fontWeight: 500 }}>Clientes Sincronizados</div>
            <Shield size={18} style={{ color: 'var(--accent-cyan)' }} />
          </div>
          <div style={{ fontSize: '1.8rem', fontWeight: 700, marginTop: '0.4rem' }}>{metrics.clientes.toLocaleString()}</div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '0.2rem' }}>
            En la base de datos central
          </div>
        </div>
      </div>

      {/* Main Table Card */}
      <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
        {/* Filter Bar */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '1rem', flexWrap: 'wrap' }}>
          {/* Search Input */}
          <div style={{ position: 'relative', minWidth: '260px', flex: 1 }}>
            <Search size={18} style={{ position: 'absolute', left: '0.8rem', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-secondary)' }} />
            <input
              type="text"
              placeholder="Buscar por Nombre, DNI, Usuario, Sede, Modelo o ID de Móvil..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              style={{
                width: '100%',
                padding: '0.65rem 0.8rem 0.65rem 2.4rem',
                borderRadius: 'var(--border-radius-sm)',
                border: '1px solid var(--border-color)',
                background: 'var(--bg-secondary)',
                color: 'var(--text-primary)',
                fontSize: '0.85rem',
                outline: 'none',
              }}
            />
          </div>

          {/* Dynamic Sede Dropdown Filter */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Building2 size={16} style={{ color: 'var(--accent-cyan)' }} />
            <select
              value={selectedSedeFilter}
              onChange={(e) => setSelectedSedeFilter(e.target.value)}
              style={{
                padding: '0.65rem 1rem',
                borderRadius: 'var(--border-radius-sm)',
                border: '1px solid var(--border-color)',
                background: 'var(--bg-secondary)',
                color: 'var(--text-primary)',
                fontSize: '0.85rem',
                outline: 'none',
                cursor: 'pointer',
              }}
            >
              <option value="TODAS" style={{ background: '#202632', color: '#fff' }}>
                Todas las Sedes
              </option>
              {sedesOptions.map((s) => (
                <option key={s.id} value={s.id.toString()} style={{ background: '#202632', color: '#fff' }}>
                  {s.nombre} ({s.etiqueta})
                </option>
              ))}
            </select>
          </div>

          {/* Role Dropdown Filter */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Shield size={16} style={{ color: '#10b981' }} />
            <select
              value={selectedRoleFilter}
              onChange={(e) => setSelectedRoleFilter(e.target.value)}
              style={{
                padding: '0.65rem 1rem',
                borderRadius: 'var(--border-radius-sm)',
                border: '1px solid var(--border-color)',
                background: 'var(--bg-secondary)',
                color: 'var(--text-primary)',
                fontSize: '0.85rem',
                outline: 'none',
                cursor: 'pointer',
              }}
            >
              <option value="TODOS" style={{ background: '#202632', color: '#fff' }}>
                Todos los Roles ({users.length})
              </option>
              <option value="STAFF" style={{ background: '#202632', color: '#fff' }}>
                Asesores / Staff ({staffUsersCount})
              </option>
              <option value="CLIENTES" style={{ background: '#202632', color: '#fff' }}>
                Socios / Clientes App ({clientUsersCount})
              </option>
            </select>
          </div>

          <div style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
            Mostrando <strong>{filteredUsers.length}</strong> de {users.length} usuarios
          </div>
        </div>

        {/* Users Table */}
        <div className="table-container">
          <table>
            <thead>
              <tr>
                <th>Asesor / Usuario</th>
                <th>DNI</th>
                <th>Rol</th>
                <th>Sede Referenciada</th>
                <th>Móvil Vinculado (Modelo e ID Único)</th>
                <th>Ubicación Registro</th>
                <th>Fecha</th>
                <th style={{ textAlign: 'center' }}>Acciones</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '2rem', color: 'var(--text-secondary)' }}>
                    Cargando usuarios...
                  </td>
                </tr>
              ) : filteredUsers.length === 0 ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '2rem', color: 'var(--text-secondary)' }}>
                    No se encontraron usuarios.
                  </td>
                </tr>
              ) : (
                filteredUsers.map((user) => {
                  const roleName = user.role?.nombre || 'asesor';
                  const userSedeName = getSedeName(user);
                  const userSedeEtiqueta = getSedeEtiqueta(user);
                  const userSedeId = (user.sede && typeof user.sede === 'object') ? user.sede.id : user.sede_id;
                  const hasGps = user.latitud_registro != null && user.longitud_registro != null;
                  const isBound = !!(user.dispositivo_id || user.dispositivo);

                  return (
                    <tr key={user.id}>
                      <td>
                        <div style={{ fontWeight: 600, color: 'var(--text-primary)' }}>{user.nombre_completo}</div>
                        <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>@{user.username}</div>
                      </td>
                      <td style={{ fontFamily: 'monospace', fontSize: '0.85rem' }}>{user.dni}</td>
                      <td>
                        <span
                          style={{
                            display: 'inline-flex',
                            alignItems: 'center',
                            gap: '0.3rem',
                            padding: '0.2rem 0.6rem',
                            borderRadius: '12px',
                            fontSize: '0.75rem',
                            fontWeight: 600,
                            textTransform: 'uppercase',
                            background: roleName === 'admin' ? 'rgba(236, 72, 153, 0.12)' : roleName === 'supervisor' ? 'rgba(168, 85, 247, 0.12)' : roleName === 'cliente' ? 'rgba(16, 185, 129, 0.15)' : 'rgba(6, 182, 212, 0.12)',
                            color: roleName === 'admin' ? '#f472b6' : roleName === 'supervisor' ? '#c084fc' : roleName === 'cliente' ? '#34d399' : '#22d3ee',
                            border: `1px solid ${roleName === 'admin' ? 'rgba(236, 72, 153, 0.3)' : roleName === 'supervisor' ? 'rgba(168, 85, 247, 0.3)' : roleName === 'cliente' ? 'rgba(16, 185, 129, 0.3)' : 'rgba(6, 182, 212, 0.3)'}`,
                          }}
                        >
                          <Shield size={12} />
                          {roleName === 'cliente' ? 'SOCIO APP' : roleName}
                        </span>
                      </td>
                      <td>
                        <div style={{ display: 'flex', flexDirection: 'column', gap: '0.2rem' }}>
                          <div style={{ display: 'flex', alignItems: 'center', gap: '0.35rem', fontSize: '0.85rem', color: 'var(--text-primary)', fontWeight: 600 }}>
                            <Building2 size={14} style={{ color: 'var(--accent-cyan)' }} />
                            <span>{userSedeName}</span>
                          </div>
                          <div style={{ display: 'flex', alignItems: 'center', gap: '0.4rem', fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
                            <span style={{ fontFamily: 'monospace', fontWeight: 700, color: 'var(--accent-cyan)' }}>
                              FK ID: #{userSedeId || 1}
                            </span>
                            <span style={{ padding: '0.1rem 0.4rem', borderRadius: '4px', background: 'rgba(6, 182, 212, 0.1)', color: '#22d3ee', fontWeight: 700, fontSize: '0.7rem' }}>
                              <Tag size={10} style={{ marginRight: '0.2rem' }} />
                              {userSedeEtiqueta}
                            </span>
                          </div>
                        </div>
                      </td>
                      <td>
                        {isBound ? (
                          <div style={{ display: 'flex', flexDirection: 'column', gap: '0.2rem' }}>
                            <div style={{ display: 'flex', alignItems: 'center', gap: '0.4rem', fontSize: '0.85rem', color: 'var(--text-primary)', fontWeight: 500 }}>
                              <Smartphone size={14} style={{ color: '#a855f7', flexShrink: 0 }} />
                              <span>{user.dispositivo || 'Dispositivo Desconocido'}</span>
                            </div>
                            {user.dispositivo_id && (
                              <div style={{ fontSize: '0.7rem', color: 'var(--text-secondary)', fontFamily: 'monospace' }}>
                                ID Hardware: <strong style={{ color: '#c084fc' }}>{user.dispositivo_id}</strong>
                              </div>
                            )}
                          </div>
                        ) : (
                          <span style={{ display: 'inline-flex', alignItems: 'center', gap: '0.3rem', padding: '0.2rem 0.5rem', borderRadius: '6px', background: 'rgba(34, 197, 94, 0.1)', color: '#4ade80', fontSize: '0.75rem', fontWeight: 500 }}>
                            <CheckCircle2 size={12} /> Listo para registrar nuevo móvil
                          </span>
                        )}
                      </td>
                      <td>
                        {hasGps ? (
                          <a
                            href={`https://www.google.com/maps?q=${user.latitud_registro},${user.longitud_registro}`}
                            target="_blank"
                            rel="noopener noreferrer"
                            style={{
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '0.3rem',
                              padding: '0.25rem 0.6rem',
                              borderRadius: '6px',
                              background: 'rgba(34, 197, 94, 0.1)',
                              color: '#4ade80',
                              border: '1px solid rgba(34, 197, 94, 0.3)',
                              fontSize: '0.75rem',
                              fontWeight: 500,
                            }}
                          >
                            <MapPin size={12} />
                            {user.latitud_registro?.toFixed(4)}, {user.longitud_registro?.toFixed(4)}
                            <ExternalLink size={10} />
                          </a>
                        ) : (
                          <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Sin GPS</span>
                        )}
                      </td>
                      <td style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
                        {user.created_at ? new Date(user.created_at).toLocaleString('es-PE', { dateStyle: 'short', timeStyle: 'short' }) : '—'}
                      </td>
                      <td style={{ textAlign: 'center' }}>
                        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '0.4rem' }}>
                        {(editorIsAdmin || roleName !== 'admin') && (
                          <button
                            onClick={() => setEditingUser(user)}
                            title="Editar datos, rol, sede o contraseña"
                            style={{
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '0.35rem',
                              padding: '0.4rem 0.75rem',
                              borderRadius: '6px',
                              background: 'rgba(6, 182, 212, 0.12)',
                              border: '1px solid rgba(6, 182, 212, 0.3)',
                              color: '#22d3ee',
                              cursor: 'pointer',
                              fontSize: '0.75rem',
                              fontWeight: 600,
                            }}
                          >
                            <Pencil size={14} /> Editar
                          </button>
                        )}
                        {isBound ? (
                          <button
                            onClick={() => handleUnbindDevice(user.id, user.nombre_completo)}
                            disabled={actionUserId === user.id}
                            title="Desvincular Dispositivo Móvil"
                            style={{
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '0.35rem',
                              padding: '0.4rem 0.75rem',
                              borderRadius: '6px',
                              background: 'rgba(239, 68, 68, 0.12)',
                              border: '1px solid rgba(239, 68, 68, 0.3)',
                              color: '#f87171',
                              cursor: actionUserId === user.id ? 'not-allowed' : 'pointer',
                              fontSize: '0.75rem',
                              fontWeight: 600,
                              transition: 'var(--transition-fast)',
                            }}
                          >
                            <ShieldOff size={14} />
                            {actionUserId === user.id ? 'Desvinculando...' : 'Desvincular Móvil'}
                          </button>
                        ) : (
                          <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)', fontStyle: 'italic' }}>Sin equipo</span>
                        )}
                        </div>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>
      </div>

      {editingUser && (
        <EditUserModal
          user={editingUser}
          roles={rolesOptions}
          sedes={sedesOptions}
          isAdmin={editorIsAdmin}
          isSelf={editingUser.username === currentUser?.username}
          onClose={() => setEditingUser(null)}
          onSaved={(msg) => {
            setEditingUser(null);
            setSuccessMsg(msg);
            fetchUsersAndSedes();
            setTimeout(() => setSuccessMsg(null), 5000);
          }}
        />
      )}
    </div>
  );
};

export default UsersManagement;
