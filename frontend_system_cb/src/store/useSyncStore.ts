import { create } from 'zustand';

export interface Advisor {
  id: string;
  name: string;
  status: 'online' | 'offline' | 'syncing' | 'waiting';
  lastSeen: string;
  deviceModel: string;
  battery: number;
  network: string;
  gpsActive: boolean;
  appVersion: string;
  region: string;
}

export interface LogItem {
  id: string;
  timestamp: string;
  message: string;
  type: 'info' | 'warning' | 'error' | 'success';
}

export interface DevOpsStatus {
  backend: boolean;
  mysql: boolean;
  redis: boolean;
  websocket: boolean;
  sync: boolean;
}

export interface QueueItem {
  device: string;
  pending: number;
  sent: number;
  waiting: number;
  lastSync: string;
}

export interface DbMetrics {
  clientes: number;
  creditos: number;
  pagos: number;
  visitas: number;
  fotografias: number;
}

interface SyncState {
  isWsConnected: boolean;
  advisors: Advisor[];
  logs: LogItem[];
  devops: DevOpsStatus;
  queues: QueueItem[];
  metrics: DbMetrics;
  
  // Actions
  setWsConnected: (connected: boolean) => void;
  addLog: (message: string, type?: LogItem['type']) => void;
  updateAdvisorStatus: (id: string, status: Advisor['status'], updates?: Partial<Advisor>) => void;
  updateDevops: (service: keyof DevOpsStatus, status: boolean) => void;
  updateQueue: (device: string, updates: Partial<QueueItem>) => void;
  setInitialData: (data: Partial<SyncState>) => void;
}

export const useSyncStore = create<SyncState>((set) => ({
  isWsConnected: false,
  advisors: [
    { id: '1', name: 'Juan Pérez', status: 'online', lastSeen: 'Ahora', deviceModel: 'Samsung A35', battery: 72, network: '4G', gpsActive: true, appVersion: 'v1.0.4', region: 'Atalaya' },
    { id: '2', name: 'Kevin Leonel', status: 'offline', lastSeen: 'Hace 3h', deviceModel: 'Xiaomi Redmi 12', battery: 45, network: 'Sin Red', gpsActive: false, appVersion: 'v1.0.4', region: 'Pucallpa' },
    { id: '3', name: 'Carlos Ramírez', status: 'syncing', lastSeen: 'Ahora', deviceModel: 'Motorola G54', battery: 89, network: 'Wi-Fi', gpsActive: true, appVersion: 'v1.0.3', region: 'Satipo' },
    { id: '4', name: 'Luis Torres', status: 'waiting', lastSeen: 'Hace 5m', deviceModel: 'Samsung A54', battery: 60, network: '3G', gpsActive: true, appVersion: 'v1.0.4', region: 'Puerto Bermúdez' }
  ],
  logs: [
    { id: '1', timestamp: '10:05', message: 'Juan Pérez sincronizó 28 pagos', type: 'success' },
    { id: '2', timestamp: '10:07', message: 'María registró un nuevo cliente en Satipo', type: 'info' },
    { id: '3', timestamp: '10:09', message: 'Tablet-004 de Kevin Leonel perdió conexión', type: 'warning' },
    { id: '4', timestamp: '10:10', message: 'Tablet-004 reconectada automáticamente', type: 'info' },
    { id: '5', timestamp: '10:11', message: 'Sync completado con éxito para Tablet-004', type: 'success' }
  ],
  devops: {
    backend: true,
    mysql: true,
    redis: true,
    websocket: true,
    sync: true
  },
  queues: [
    { device: 'Tablet 001', pending: 22, sent: 120, waiting: 22, lastSync: '10:11' },
    { device: 'Tablet 002', pending: 0, sent: 340, waiting: 0, lastSync: '10:05' },
    { device: 'Tablet 003', pending: 142, sent: 120, waiting: 22, lastSync: '09:45' }
  ],
  metrics: {
    clientes: 25812,
    creditos: 18420,
    pagos: 210458,
    visitas: 56210,
    fotografias: 80231
  },

  setWsConnected: (connected) => set({ isWsConnected: connected }),
  
  addLog: (message, type = 'info') => set((state) => {
    const now = new Date();
    const timestamp = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`;
    const newLog: LogItem = {
      id: Math.random().toString(),
      timestamp,
      message,
      type
    };
    return { logs: [newLog, ...state.logs.slice(0, 49)] }; // Cap at 50 logs
  }),

  updateAdvisorStatus: (id, status, updates = {}) => set((state) => ({
    advisors: state.advisors.map(adv => 
      adv.id === id 
        ? { ...adv, status, ...updates, lastSeen: status === 'online' || status === 'syncing' ? 'Ahora' : adv.lastSeen } 
        : adv
    )
  })),

  updateDevops: (service, status) => set((state) => ({
    devops: { ...state.devops, [service]: status }
  })),

  updateQueue: (device, updates) => set((state) => {
    const exists = state.queues.some(q => q.device === device);
    if (!exists) {
      const now = new Date();
      const lastSync = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`;
      return {
        queues: [...state.queues, { device, pending: 0, sent: 0, waiting: 0, lastSync, ...updates }]
      };
    }
    return {
      queues: state.queues.map(q => q.device === device ? { ...q, ...updates } : q)
    };
  }),

  setInitialData: (data) => set((state) => ({ ...state, ...data }))
}));
