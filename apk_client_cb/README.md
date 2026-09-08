# 📱 Módulo APK Cliente (`apk_client_cb`) — Portal de Socios (CAC Múltiples CB)

Aplicación móvil moderna en **Flutter** para los socios y clientes de la **Cooperativa de Ahorro y Crédito Múltiples CB**. Permite la consulta detallada de préstamos activos, estado de cuenta, cronograma de cuotas, simulador de ampliación y opciones de pago con una experiencia de usuario (UX/UI) elegante y fluida en modo oscuro *Glassmorphic*.

---

## 🚀 Funcionalidades Principales

### 💳 1. Resumen Hero de Crédito Activo (`HomeTab`)
- Muestra el saldo pendiente a la fecha, monto original prestado, porcentaje de amortización y barra de progreso.
- Badge con la próxima cuota a vencer (monto y fecha límite).
- Accesos rápidos: Pagar cuota, Ver contrato, Simular crédito y Contactar con el asesor de la Sede.

### 📜 2. Mis Préstamos (`CreditsTab`)
- Listado de contratos vigentes y cancelados.
- Tarjetas interactivas con estado de crédito (`Vigente`, `En Mora`, `Cancelado`), desglose de plazo e interés nominal aplicable.

### 📅 3. Cronograma de Pagos (`ScheduleTab`)
- Vista detallada de cuota por cuota con filtros por estado (`Todas`, `Pendientes`, `Pagadas`).
- Indicadores visuales de descuento por planilla e insignias de verificación de cuota cubierta.

### 🔐 4. Autenticación y Perfil (`ClientAuthScreen` & `ProfileTab`)
- Inicio de sesión por DNI y clave/PIN.
- **Soporte para Biometría Novedosa:** Huella digital / reconocimiento facial mediante `local_auth`.
- Datos personales del socio, teléfonos de contacto y direcciones de atención en Sede Pucallpa y Sede Atalaya.

### 🧮 5. Modales Interactivos
- **Detalle de Contrato (`CreditDetailModal`):** Desglose completo de capital e intereses.
- **Canales de Pago (`PaymentModal`):** Cuentas bancarias Banco de la Nación / CCI e instrucciones para abonar cuotas.
- **Simulador de Ampliación (`CreditSimulatorModal`):** Sliders dinámicos para estimar cuotas en caso de refinanciamiento o nuevo préstamo.

---

## 🛠️ Tecnologías

- **Framework:** Flutter (Dart ^3.12.2)
- **Gestión de Estado:** `flutter_riverpod` (v3.4.2)
- **Cliente HTTP:** `dio`
- **Almacenamiento Seguro:** `flutter_secure_storage`
- **Biometría:** `local_auth`
- **Diseño UI:** Google Fonts Outfit, Glassmorphism, Tema Oscuro Slate.

---

## 📱 Compilación e Instalación

Para compilar el APK Release ejecutable:

```bash
cd apk_client_cb
flutter pub get
flutter build apk --release
```

**Ubicación del ejecutable:**
`apk_client_cb/build/app/outputs/flutter-apk/app-release.apk`
