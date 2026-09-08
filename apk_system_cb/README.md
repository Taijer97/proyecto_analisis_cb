# 📱 Módulo APK Móvil — Sistema de Créditos (Cooperativa Múltiples CB)

Aplicación móvil y tablet desarrollada en **Flutter** para la evaluación crediticia, lectura directa de boletas electrónicas MINEDU en PDF y consulta offline/online de clientes por DNI.

> **Nota:** Este proyecto se conecta con la API del **Backend Server (`backend_system_cb`)** y se administra desde el **Panel Web (`frontend_system_cb`)**. Para ver la documentación general del sistema completo, consulte el [README raíz del proyecto](../README.md).

---

## 🚀 Funcionalidades Mapeadas en la App (100% Precisión)

### 📄 Analizador Secuencial de Boletas PDF (MINEDU)
El módulo `BoletaFieldAccumulator` procesa archivos PDF de boletas de pago electrónicas vectoriales sin requerir OCR en imágenes, logrando extracción en milisegundos:

1. **📅 1. Fecha de Boleta:** Detección de periodo (ej. `JULIO - 2026`).
2. **🪪 2. DNI (8 dígitos):** Extracción del documento de identidad.
3. **🎁 3. Ingresos No Afectos:** Captura de `Grat.Aguinaldo` y `Bonif.Escolar`.
4. **🏢 4. Descuentos Cooperativa CB:** Coincidencia de palabra exacta con expresiones regulares (`\bMULTIPLESCB\b` o `\bCOOPMULT\b`).
5. **💵 5. Total Ingresos:** Remuneración bruta total.
6. **📉 6. Total Descuentos:** Retenciones totales en planilla.

---

## 🛠️ Tecnologías y Librerías

- **Framework:** Flutter (Dart ^3.12.2)
- **Gestión de Estado:** `flutter_riverpod`
- **Extracción de PDF:** `syncfusion_flutter_pdf`
- **Selector de Archivos:** `file_selector` (limitado exclusivamente a `.pdf`)
- **Base de Datos Local:** `drift` (SQLite) + `sqlite3_flutter_libs`
- **Seguridad y Biometría:** `local_auth`, `flutter_secure_storage`

---

## 📱 Compilar y Generar el APK

Para generar la versión de producción instalable en dispositivos Android:

```bash
flutter pub get
flutter build apk --release
```

**Ruta del APK generado:**
`build/app/outputs/flutter-apk/app-release.apk`
