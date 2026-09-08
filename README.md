# 🏢 Sistema Integral de Créditos & Portal de Socios — Cooperativa Múltiples CB (2026)

Plataforma empresarial de la **Cooperativa de Ahorro y Crédito Múltiples CB**, integrada por **Frontend Web**, **Backend API Server**, **Aplicación Móvil para Asesores (`apk_system_cb`)** y **Aplicación Móvil para Clientes (`apk_client_cb`)**.

---

## 📐 Arquitectura General del Sistema

```text
               ┌─────────────────────────────────────────────────────────┐
               │        💻 Frontend Web (frontend_system_cb)             │
               │        • Panel de Administración React + Vite           │
               └────────────────────────────┬────────────────────────────┘
                                            │ (HTTP / REST API)
                                            ▼
┌────────────────────────────────────────────────────────────────────────┐
│               ⚙️ Backend Server (backend_system_cb)                     │
│               • API REST Python (FastAPI / Flask) + MySQL              │
│               • Sincronización de Clientes, UGELs y Padrón MINEDU       │
└───────────────▲──────────────────────────────────────────▲─────────────┘
                │ (REST / Sync Engine)                     │ (REST API)
┌───────────────┴─────────────────────────┐  ┌─────────────┴─────────────┐
│  📱 App Asesores (apk_system_cb)        │  │  📱 App Clientes          │
│  • Lector de Boletas PDF MINEDU         │  │     (apk_client_cb)       │
│  • Evaluación de Liquidez Crediticia    │  │  • Consulta de Saldos     │
│  • Búsqueda DNI Offline/Online          │  │  • Cronograma & Pagos     │
└─────────────────────────────────────────┘  └───────────────────────────┘
```

---

## 🛠️ Módulos del Sistema

### 📱 1. App Cliente / Socio (`apk_client_cb`) — APK Flutter
- **Propósito:** Permite a los socios de la cooperativa consultar en tiempo real su estado de cuenta, saldo pendiente, cuotas mensuales, historial de pagos y simulación de ampliación de crédito.
- **Tecnologías:** Flutter (Dart ^3.12.2), Riverpod, Dio, Secure Storage, Local Auth (Biometría).
- **Compilar APK:** `cd apk_client_cb && flutter build apk --release`

### 📱 2. App Asesores de Crédito (`apk_system_cb`) — APK Flutter
- **Propósito:** Herramienta para asesores de campo y analistas con lector directo de boletas electrónicas MINEDU en PDF (extracción de los 6 campos objetivo al 100% de precisión), evaluación de margen disponible y sincronización SQLite local.
- **Tecnologías:** Flutter, Riverpod, Drift (SQLite), Syncfusion PDF.
- **Compilar APK:** `cd apk_system_cb && flutter build apk --release`

### 💻 3. Panel Web Administrativo (`frontend_system_cb`)
- **Propósito:** Dashboard web para monitoreo de operaciones, gestión de sedes (Pucallpa, Atalaya) y reportería.
- **Tecnologías:** React, TypeScript, Vite, Tailwind.
- **Ejecutar:** `cd frontend_system_cb && npm run dev`

### ⚙️ 4. Servidor Backend & API (`backend_system_cb`)
- **Propósito:** API REST centralizada y base de datos relacional MySQL.
- **Tecnologías:** Python (FastAPI / Flask), SQLAlchemy, MySQL Database.
- **Ejecutar:** `cd backend_system_cb && python app/main.py`
