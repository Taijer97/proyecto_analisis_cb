// Sesión del panel administrativo (JWT emitido por /auth/login).
export const API_BASE_URL: string = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

const TOKEN_KEY = 'cb_panel_token';
const USER_KEY = 'cb_panel_user';

export const PANEL_ROLES = ['admin', 'supervisor'];

export interface PanelUser {
  username: string;
  role: string;
  nombre_completo?: string | null;
  sede?: string | null;
}

function safeGet(key: string): string | null {
  try {
    return localStorage.getItem(key);
  } catch {
    return null;
  }
}

export function getToken(): string | null {
  return safeGet(TOKEN_KEY);
}

export function getUser(): PanelUser | null {
  const raw = safeGet(USER_KEY);
  if (!raw) return null;
  try {
    return JSON.parse(raw) as PanelUser;
  } catch {
    return null;
  }
}

export function setSession(token: string, user: PanelUser) {
  try {
    localStorage.setItem(TOKEN_KEY, token);
    localStorage.setItem(USER_KEY, JSON.stringify(user));
  } catch {
    // almacenamiento no disponible: la sesión dura solo mientras la pestaña siga abierta
  }
}

export function logout() {
  try {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
  } catch {
    /* noop */
  }
  window.location.reload();
}

export async function login(username: string, password: string): Promise<PanelUser> {
  const res = await fetch(`${API_BASE_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username, password }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    throw new Error(data?.detail || 'Usuario o contraseña incorrectos');
  }
  if (!PANEL_ROLES.includes(data.role)) {
    throw new Error('Tu usuario no tiene acceso al panel administrativo.');
  }
  const user: PanelUser = {
    username: data.username,
    role: data.role,
    nombre_completo: data.nombre_completo,
    sede: data.sede,
  };
  setSession(data.access_token, user);
  return user;
}

/**
 * Añade el token Bearer a todas las peticiones fetch dirigidas a la API
 * y cierra la sesión si el backend responde 401 (token vencido o inválido).
 */
export function installAuthFetch() {
  const originalFetch = window.fetch.bind(window);
  window.fetch = async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = typeof input === 'string' ? input : input instanceof URL ? input.href : input.url;
    const isApi = url.startsWith(API_BASE_URL);
    const isLogin = url.startsWith(`${API_BASE_URL}/auth/login`);
    const token = getToken();

    if (isApi && token && !isLogin) {
      const headers = new Headers(init?.headers || (input instanceof Request ? input.headers : undefined));
      if (!headers.has('Authorization')) headers.set('Authorization', `Bearer ${token}`);
      init = { ...init, headers };
    }

    const res = await originalFetch(input, init);
    if (isApi && !isLogin && res.status === 401 && token) {
      logout();
    }
    return res;
  };
}
