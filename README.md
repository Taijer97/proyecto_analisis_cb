# 🏢 Sistema de Créditos — Cooperativa Múltiples CB (2026)

Repositorio central del sistema integral de crédito y evaluación de liquidez para la **Cooperativa de Ahorro y Crédito Múltiples CB**.

---

## 📂 Contenido del Repositorio

- **`apk_system_cb/`**: Aplicación móvil y tablet desarrollada en **Flutter** para asesores de crédito y analistas.
  - Subida y lectura automática de Boletas de Pago PDF (MINEDU).
  - Búsqueda en tiempo real u offline de clientes por DNI.
  - Simulador de créditos y evaluación de margen disponible.
  - Autenticación biométrica y seguridad local.

---

## 🚀 Inicio Rápido

Para compilar la aplicación móvil, diríjase al directorio `apk_system_cb`:

```bash
cd apk_system_cb
flutter pub get
flutter build apk --release
```

El archivo ejecutable se generará en:
`apk_system_cb/build/app/outputs/flutter-apk/app-release.apk`
