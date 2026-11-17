import { useSyncStore } from '../store/useSyncStore';
import { getToken } from './auth';

class NocWebSocketService {
  private ws: WebSocket | null = null;
  private url: string;
  private reconnectAttempts = 0;
  private maxReconnectAttempts = 5;
  private reconnectInterval = 3000; // 3 seconds
  private pingInterval: number | null = null;

  constructor() {
    this.url = import.meta.env.VITE_WS_URL || 'ws://localhost:8000/api/v1/ws';
  }

  connect() {
    if (this.ws && (this.ws.readyState === WebSocket.OPEN || this.ws.readyState === WebSocket.CONNECTING)) {
      return;
    }

    try {
      const token = getToken();
      if (!token) return;
      const sep = this.url.includes('?') ? '&' : '?';
      this.ws = new WebSocket(`${this.url}${sep}client_type=react&token=${encodeURIComponent(token)}`);

      this.ws.onopen = () => {
        console.log('NOC: Conexión WebSocket establecida.');
        useSyncStore.getState().setWsConnected(true);
        useSyncStore.getState().addLog('Conectado al Centro de Comando (WebSockets)', 'success');
        this.reconnectAttempts = 0;
        this.startHeartbeat();
      };

      this.ws.onclose = (event) => {
        console.log(`NOC: Conexión WebSocket cerrada (${event.reason || 'Sin razón'}).`);
        useSyncStore.getState().setWsConnected(false);
        this.stopHeartbeat();
        this.attemptReconnect();
      };

      this.ws.onerror = (error) => {
        console.error('NOC: Error en WebSocket:', error);
        this.ws?.close();
      };

      this.ws.onmessage = (messageEvent) => {
        try {
          const payload = JSON.parse(messageEvent.data);
          this.handleEvent(payload.event, payload.data);
        } catch (e) {
          console.warn('NOC: Evento de WebSocket no parseable:', messageEvent.data);
        }
      };

    } catch (err) {
      console.error('NOC: Error al intentar inicializar el WebSocket:', err);
      this.attemptReconnect();
    }
  }

  disconnect() {
    if (this.ws) {
      this.ws.close();
    }
    this.stopHeartbeat();
  }

  private startHeartbeat() {
    // Send a heartbeat ping every 30 seconds to keep connection alive
    this.pingInterval = window.setInterval(() => {
      if (this.ws && this.ws.readyState === WebSocket.OPEN) {
        this.ws.send(JSON.stringify({ event: 'ping' }));
      }
    }, 30000);
  }

  private stopHeartbeat() {
    if (this.pingInterval) {
      clearInterval(this.pingInterval);
      this.pingInterval = null;
    }
  }

  private attemptReconnect() {
    if (this.reconnectAttempts >= this.maxReconnectAttempts) {
      console.warn('NOC: Máximo de intentos de reconexión WebSocket alcanzado.');
      useSyncStore.getState().addLog('Error crítico: No se pudo restablecer el WebSocket', 'error');
      return;
    }

    this.reconnectAttempts++;
    console.log(`NOC: Intentando reconexión en ${this.reconnectInterval / 1000}s (Intento ${this.reconnectAttempts}/${this.maxReconnectAttempts})...`);
    
    setTimeout(() => {
      this.connect();
    }, this.reconnectInterval);
  }

  private listeners: { [key: string]: Function[] } = {};

  registerListener(event: string, callback: Function) {
    if (!this.listeners[event]) {
      this.listeners[event] = [];
    }
    this.listeners[event].push(callback);
  }

  unregisterListener(event: string, callback: Function) {
    if (!this.listeners[event]) return;
    this.listeners[event] = this.listeners[event].filter(cb => cb !== callback);
  }

  private handleEvent(event: string, data: any) {
    const store = useSyncStore.getState();

    // Call registered custom listeners
    if (this.listeners[event]) {
      this.listeners[event].forEach(cb => cb(data));
    }

    switch (event) {
      case 'sync_status':
        // Update advisor state (e.g. Juan Pérez -> online, offline, syncing)
        if (data.id && data.status) {
          store.updateAdvisorStatus(data.id, data.status, data.updates);
          const name = store.advisors.find(a => a.id === data.id)?.name || `Asesor ${data.id}`;
          const statusIcon = data.status === 'online' ? '🟢' : data.status === 'syncing' ? '⚙️' : data.status === 'waiting' ? '🟡' : '🔴';
          store.addLog(`${name} cambió su estado a ${statusIcon} ${data.status.toUpperCase()}`, 'info');
        }
        break;

      case 'log_event':
        // Dynamic logs from backend
        if (data.message) {
          store.addLog(data.message, data.type || 'info');
        }
        break;

      case 'metrics_update':
        if (data) {
          // Correctly merge nested metrics to avoid overwriting and losing other counter values
          const currentStore = useSyncStore.getState();
          const mergedMetrics = data.metrics 
            ? { ...currentStore.metrics, ...data.metrics }
            : currentStore.metrics;

          useSyncStore.getState().setInitialData({
            ...data,
            metrics: mergedMetrics
          });
        }
        break;

      case 'devops_update':
        // Monitor MySQL, Redis, API health
        if (data.service) {
          store.updateDevops(data.service, data.status === true);
          if (data.status === false) {
            store.addLog(`¡ALERTA DE SISTEMA! El servicio ${data.service.toUpperCase()} reporta inestabilidad`, 'error');
          }
        }
        break;

      case 'queue_update':
        // Synchronizer queues details
        if (data.device) {
          store.updateQueue(data.device, {
            pending: data.pending,
            sent: data.sent,
            waiting: data.waiting,
            lastSync: data.lastSync
          });
        }
        break;

      case 'pong':
        // Keep-alive acknowledgment
        break;

      default:
        console.log(`NOC: Evento WebSocket no manejado: ${event}`, data);
    }
  }

  send(event: string, data: any) {
    if (this.ws && this.ws.readyState === WebSocket.OPEN) {
      this.ws.send(JSON.stringify({ event, data }));
    } else {
      console.warn('NOC: Imposible enviar. WebSocket no está abierto.');
    }
  }
}

export const nocWebSocket = new NocWebSocketService();
export default nocWebSocket;
