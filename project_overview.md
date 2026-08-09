# 🏢 Sistema Integral de Evaluación Crediticia y Boletas — Cooperativa Múltiples CB

Este documento proporciona una visión general técnica y arquitectónica completa del proyecto **Cooperativa Múltiples CB**, diseñado para facilitar la evaluación crediticia y la gestión de cobranza y visitas en campo.

---

## 📐 Arquitectura General del Sistema

El proyecto consta de tres componentes principales que interactúan entre sí a través de protocolos REST y WebSockets:

```mermaid
graph TD
    A[📱 App Móvil - apk_system_cb] -->|REST API & WebSockets| B[⚙️ Backend Server - backend_system_cb]
    C[💻 Frontend Web - frontend_system_cb] -->|REST API & WebSockets| B
    B -->|SQL Alchemy / Async| D[(💾 Base de Datos MySQL)]
    B -->|Consultas DNI / Convenios| E[🔌 API Externa Jamuywasi]
```

### 1. 📱 Aplicación Móvil (`apk_system_cb`)
* **Tecnologías:** Flutter (Dart), Riverpod, Drift (SQLite local), Syncfusion PDF Engine, Google ML Kit Text Recognition.
* **Función:** Herramienta de campo para los asesores. Permite realizar visitas a clientes, registrar cobranzas y evaluar su liquidez crediticia analizando boletas electrónicas del MINEDU.
* **Procesamiento de Boletas (2 modalidades):**
  1. **OCR en Vivo (Cámara):** Extrae texto de imágenes usando Google ML Kit y acumula los datos por zonas fijas de la boleta (`BoletaZoneMapper` + `BoletaFieldAccumulator`).
  2. **PDF Vectorial Directo (Carga de archivo):** Utiliza Syncfusion PDF para extraer el texto digital completo, procesándolo secuencialmente sin OCR (`mergeRawPdfLines` en `BoletaFieldAccumulator`) para garantizar un **100% de precisión** en los campos críticos.

### 2. ⚙️ Servidor Backend (`backend_system_cb`)
* **Tecnologías:** Python 3.10+, FastAPI, SQLAlchemy (Async/aiomysql), Uvicorn, WebSockets.
* **Función:** Centraliza la lógica de negocio, expone la API REST, gestiona la sincronización offline/online de créditos y coordina eventos en tiempo real con el panel web mediante WebSockets.
* **Seguridad (Device Binding):** Vincula las cuentas de los asesores con el ID único de hardware de su teléfono (`dispositivo_id`) para evitar accesos múltiples desde distintos terminales.

### 3. 💻 Panel Web de Monitoreo (`frontend_system_cb`)
* **Tecnologías:** React, TypeScript, Vite, Tailwind CSS, Lucide Icons, WebSockets.
* **Función:** Panel administrativo (Operations NOC) para supervisores y administradores. Permite el monitoreo en tiempo real de asesores, visualización de trayectorias GPS, carga masiva del padrón docente de UGELs, envío de comunicados/notificaciones push y actualización remota de la App Móvil subiendo archivos APK.

---

## 🗄️ Estructura de la Base de Datos (MySQL)

El modelo de datos definido en [models.py](file:///d:/proyecto_analisis_cb/backend_system_cb/app/models.py) soporta la operación asíncrona offline-first de la app móvil. A continuación se detallan las tablas principales:

### Seguridad y Estructura Organizativa
* **`roles`:** Define los privilegios en el sistema (`admin`, `supervisor`, `asesor`).
* **`sedes`:** Representa las agencias o sucursales físicas asociadas a convenios (ej. Pucallpa, Atalaya, Satipo).
* **`usuarios`:** Almacena los asesores y administradores. Registra datos de seguridad de hardware como `dispositivo_id` y `dispositivo` para el bloqueo de terminales.

### Clientes y Créditos
* **`clientes`:** Información demográfica de los docentes evaluados.
* **`creditos`:** Préstamos vigentes o pendientes de pago. Contiene montos prestados, saldos acumulados y el convenio asignado.
* **`cronograma_pagos`:** Las cuotas del crédito con su estado (`Pagado`, `NO_COBRADA`, `FALTANTE`).
* **`pagos`:** Amortizaciones registradas en campo (con referencias a coordenadas GPS y firma digital).

### Operación y Sincronización en Campo
* **`visitas`:** Evaluaciones e inspecciones registradas por los asesores.
* **`cobranzas`:** Acuerdos y promesas de pago asociados a una visita.
* **`gps`:** Bitácora de tracking con coordenadas en tiempo real de los asesores en ruta.
* **`sync_queue`:** Cola de auditoría para procesar inserciones/actualizaciones en lote provenientes de SQLite offline.

### Padrón UGEL y Comunicados
* **`data_ugel_full`:** Base de datos maestra de docentes cargada vía CSV. Almacena sueldo bruto, descuentos de planilla, liquidez calculada y estado de cese del MINEDU.
* **`comunicados`** y **`comunicado_lecturas`:** Mensajes generales para los asesores en la App Móvil.
* **`app_versions`:** Control de actualizaciones automáticas para distribuir APKs oficiales.

---

## 📋 Reglas de Extracción de la Boleta (MINEDU)

Para el análisis de liquidez en la App Móvil ([boleta_field_accumulator.dart](file:///d:/proyecto_analisis_cb/apk_system_cb/lib/features/boleta/data/boleta_field_accumulator.dart)), se definieron **6 campos clave obligatorios** que determinan si una boleta es procesable:

| Campo | Regla de Extracción / Match | Criterio de Aceptación |
| :--- | :--- | :--- |
| **1. Fecha Boleta** | Regex de meses y años en español: `\b(ENERO\|FEBRERO\|...)\s*[-/]\s*\d{4}\b` | Obligatorio para determinar vigencia. |
| **2. DNI Titular** | Patrón numérico exacto de 8 dígitos `\b\d{8}\b` (excluyendo RUCs). | Debe coincidir con el cliente consultado. |
| **3. Ingresos No Afectos** | Suma de montos cuyas etiquetas contengan `BONIF`, `ESCOLAR`, `AGUINALDO` o `GRAT`. | No afectan el cálculo de liquidez ordinaria. |
| **4. Descuentos Coop CB** | Filtrado estricto bajo expresiones exactas `\bMULTIPLESCB\b` o `\bCOOPMULT\b`. | Identifica retenciones vigentes a favor de la cooperativa. |
| **5. Total Ingresos** | Suma total detectada de la columna izquierda o parseo de la etiqueta `TOTAL INGRESOS`. | Base bruta de evaluación. |
| **6. Total Descuentos** | Suma total detectada de la columna derecha o parseo de la etiqueta `TOTAL DESCUENTOS`. | Base de retención de planilla. |

---

## 🔌 Canales de Sincronización y Endpoints Clave

El motor de sincronización asíncrono está en [sync.py](file:///d:/proyecto_analisis_cb/backend_system_cb/app/routers/sync.py):

* **`POST /api/v1/sync/upload`:** Recibe la cola local sqlite del teléfono.
  - Procesa e inserta pagos y actualiza saldos locales.
  - Registra visitas con comentarios enriquecidos con datos de liquidez calculados offline.
  - Guarda logs GPS y actualiza el NOC en tiempo real enviando un mensaje por WebSocket.
* **`GET /api/v1/sync/query/{dni}`:** Endpoint centralizado de búsqueda.
  - Primero busca los datos maestros en la tabla local `data_ugel_full` para precargar el sueldo del docente.
  - Posteriormente consulta la API externa `https://gnsis-api.jamuywasi.com/api/credito/{dni}` para obtener el estado financiero actual del docente en Cooperativa CB, actualizando la base de datos MySQL local de forma transparente.
* **`GET /api/v1/sync/delta`:** Retorna registros creados/modificados desde un timestamp ISO específico. Esencial para que la base de datos local Drift (SQLite) de la app móvil se mantenga al día al recuperar cobertura.
* **`GET /api/v1/sync/metrics`:** Genera el consolidado en tiempo real para el Dashboard NOC (React).
