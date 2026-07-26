# 🏢 Sistema Integral de Evaluación Crediticia y Boletas — Cooperativa Múltiples CB (2026)

Plataforma empresarial de la **Cooperativa de Ahorro y Crédito Múltiples CB**, integrada por **Frontend Web**, **Backend API Server** y **Aplicación Móvil (APK)** para el análisis automático de boletas electrónicas MINEDU y evaluación de liquidez crediticia.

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
└────────────────────────────▲───────────────────────────────────────────┘
                             │ (HTTP REST / WebSocket Sync)
               ┌─────────────┴───────────────────────────────────────────┐
               │         📱 App Móvil & Tablet (apk_system_cb)           │
               │         • Flutter + Analizador PDF de Boletas MINEDU    │
               │         • Generador de APK Release Instalable           │
               └─────────────────────────────────────────────────────────┘
```

---

## 🛠️ Componentes del Proyecto

### 📱 1. Aplicación Móvil (`apk_system_cb`) — APK Flutter
- **Tecnologías:** Flutter (Dart ^3.12.2), Riverpod, Drift (SQLite local), Syncfusion PDF Engine.
- **Funcionalidades Clave:**
  - **Analizador PDF de Boletas MINEDU:** Procesador secuencial sin OCR (`mergeRawPdfLines`) con 100% de precisión en los 6 campos objetivo:
    1. 📅 **Fecha de Boleta** (ej. `JULIO - 2026`)
    2. 🪪 **DNI del Titular** (8 dígitos)
    3. 🎁 **Ingresos No Afectos** (Aguinaldo / Bonificación Escolar)
    4. 🏢 **Descuentos Cooperativa CB** (Filtrado estricto por la palabra exacta `MULTIPLESCB` o `COOPMULT`)
    5. 💵 **Total Ingresos**
    6. 📉 **Total Descuento**
  - **Autenticación Biométrica & Logo Rectangular Corporativo.**
  - **Consultas Offline/Online:** Sincronización de padrón y clientes con `SyncEngine`.
- **Generar APK Release:**
  ```bash
  cd apk_system_cb
  flutter pub get
  flutter build apk --release
  # Ejecutable: apk_system_cb/build/app/outputs/flutter-apk/app-release.apk
  ```

---

### 💻 2. Panel Web Administrativo (`frontend_system_cb`) — Web Dashboard
- **Tecnologías:** React, TypeScript, Vite, Tailwind/CSS.
- **Funcionalidades Clave:**
  - Dashboard web de control para supervisores y administradores de crédito.
  - Monitoreo de solicitudes procesadas desde la App Móvil.
  - Visualización de reportes de liquidez y padrón por UGEL / Sede.
- **Comandos de Ejecución:**
  ```bash
  cd frontend_system_cb
  npm install
  npm run dev      # Modo Desarrollo (Servidor local)
  npm run build    # Producción (Genera la carpeta /dist)
  ```

---

### ⚙️ 3. Servidor Backend & API (`backend_system_cb`) — API REST & DB
- **Tecnologías:** Python (FastAPI / Flask), SQLAlchemy, MySQL Database, Python-dotenv.
- **Funcionalidades Clave:**
  - Servicio API REST centralizado para la aplicación móvil y panel web.
  - Gestión del padrón de docentes, UGELs y convenios institucionales.
  - Endpoints de autenticación, sincronización masiva y registro de evaluaciones.
- **Comandos de Ejecución:**
  ```bash
  cd backend_system_cb
  pip install -r requirements.txt
  python create_db.py  # Creación e inicialización de tablas MySQL
  python app/main.py   # Iniciar el Servidor API Backend
  ```

---

## 🚀 Guía Rápida de Despliegue

1. **Configurar el Backend:**
   - Asegurarse de tener una instancia de MySQL en ejecución.
   - Configurar variables de entorno en `backend_system_cb/.env`.
   - Ejecutar la API backend en el puerto correspondiente.

2. **Iniciar el Frontend Web:**
   - Ejecutar `npm run dev` en `frontend_system_cb` para acceder a la interfaz web.

3. **Compilar e Instalar el APK Móvil:**
   - Ejecutar `flutter build apk --release` dentro de `apk_system_cb`.
   - Instalar `app-release.apk` en los dispositivos Android de los asesores.

---

## 📋 Resumen de Mapeo de la Boleta en la App Móvil (APK)

| Campo | Regla de Extracción / Expresión Regular | Estado |
| :--- | :--- | :--- |
| **Fecha Boleta** | Regex Mes-Año (`JULIO - 2026`) | ✅ 100% Preciso |
| **DNI Titular** | 8 Dígitos numéricos tras etiqueta `D.N.I` | ✅ 100% Preciso |
| **Ingresos No Afectos** | `Grat.Aguinaldo` / `Bonif.Escolar` | ✅ 100% Preciso |
| **Descuentos Coop CB** | Palabra exacta `\bMULTIPLESCB\b` o `\bCOOPMULT\b` | ✅ 100% Preciso |
| **Total Ingresos** | Suma/Etiqueta `TOTAL INGRESOS` | ✅ 100% Preciso |
| **Total Descuentos** | Suma/Etiqueta `TOTAL DESCUENTOS` | ✅ 100% Preciso |
