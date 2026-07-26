import 'package:flutter/material.dart';
import '../../data/boleta_field_accumulator.dart';

/// Overlay visual interactivo que proyecta la cuadrícula física de la boleta
/// sobre la vista previa de la cámara.
///
/// Muestra las zonas divididas (Encabezado, Datos Personales 3 cols, Ingresos/Descuentos, Totales)
/// y las enmarca en VERDE con un check ✅ cuando esa zona específica ya ha sido
/// capturada por el escáner.
class BoletaGridOverlay extends StatelessWidget {
  final BoletaFieldAccumulator accumulator;
  final bool isScanning;

  const BoletaGridOverlay({
    super.key,
    required this.accumulator,
    required this.isScanning,
  });

  @override
  Widget build(BuildContext context) {
    final status = accumulator.fieldStatus;

    // Estados de los 6 campos objetivo
    final hasFechaBoleta = status['Fecha Boleta'] ?? false;
    final hasDni = status['DNI (8 dígitos)'] ?? false;
    final hasIngresosNoAfectos = status['Ingresos No Afectos'] ?? false;
    final hasDescuentosCooperativas = status['Descuentos Coop (MULTIPLESCB)'] ?? false;
    final hasTotalIngresos = status['Total Ingresos'] ?? false;
    final hasTotalDescuentos = status['Total Descuentos'] ?? false;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Marco contenedor de la boleta (proporción aproximada hoja A4 vertical)
        final marginH = constraints.maxWidth * 0.06;
        final topMargin = constraints.maxHeight * 0.08;
        final boxW = constraints.maxWidth - (marginH * 2);
        final boxH = constraints.maxHeight * 0.68;

        return Stack(
          children: [
            // Contenedor principal de la hoja
            Positioned(
              left: marginH,
              top: topMargin,
              width: boxW,
              height: boxH,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isScanning
                        ? const Color(0xFF1691D5).withValues(alpha: 0.6)
                        : Colors.white24,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    // ── Zona 0: Encabezado (12% alto) ─────────────────────
                    _buildSectionHeader(
                      title: 'FECHA BOLETA (Ej. JUNIO - 2026)',
                      isDetected: hasFechaBoleta,
                      flex: 12,
                    ),

                    // ── Zona 1: Datos Personales (43% alto) ───────────────
                    Expanded(
                      flex: 43,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: hasDni
                                ? Colors.teal.withValues(alpha: 0.8)
                                : Colors.white12,
                            width: hasDni ? 2 : 1,
                          ),
                          color: hasDni
                              ? Colors.teal.withValues(alpha: 0.08)
                              : Colors.transparent,
                        ),
                        child: Stack(
                          children: [
                            Row(
                              children: [
                                _colGuide('Datos Personales', false),
                                _colGuide('Doc / Servidor', false),
                                _colGuide('D.N.I (8 DÍGITOS)', hasDni),
                              ],
                            ),
                            Positioned(
                              top: 2,
                              left: 4,
                              child: _sectionBadge(
                                'D.N.I (8 DÍGITOS)',
                                hasDni,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ── Zona 2: Código Modular IE (5% alto) ───────────────
                    _buildSectionHeader(
                      title: 'CÓDIGO MODULAR IE',
                      isDetected: accumulator.codigoModularIe != null,
                      flex: 5,
                    ),

                    // ── Zona 3: Tablas Ingresos / Descuentos (18% alto) ───
                    Expanded(
                      flex: 18,
                      child: Row(
                        children: [
                          // Columna Izquierda: Ingresos & No Afectos
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: hasTotalIngresos
                                      ? Colors.teal.withValues(alpha: 0.8)
                                      : Colors.white12,
                                ),
                                color: hasTotalIngresos
                                    ? Colors.teal.withValues(alpha: 0.08)
                                    : Colors.transparent,
                              ),
                              padding: const EdgeInsets.all(4),
                              child: Stack(
                                children: [
                                  _sectionBadge('INGRESOS (Bonif.Esc / Aguinaldo)', hasIngresosNoAfectos),
                                ],
                              ),
                            ),
                          ),
                          // Columna Derecha: Descuentos & Cooperativas
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: (hasTotalDescuentos || hasDescuentosCooperativas)
                                      ? Colors.teal.withValues(alpha: 0.8)
                                      : Colors.white12,
                                ),
                                color: (hasTotalDescuentos || hasDescuentosCooperativas)
                                    ? Colors.teal.withValues(alpha: 0.08)
                                    : Colors.transparent,
                              ),
                              padding: const EdgeInsets.all(4),
                              child: Stack(
                                children: [
                                  _sectionBadge('DESCUENTOS (MULTIPLESCB / COOP)', hasDescuentosCooperativas),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ── Zona 4 y 5: Totales (14% alto) ────────────────────
                    Expanded(
                      flex: 14,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: (hasTotalIngresos && hasTotalDescuentos)
                                ? Colors.teal.withValues(alpha: 0.8)
                                : Colors.white12,
                            width: (hasTotalIngresos && hasTotalDescuentos) ? 2 : 1,
                          ),
                          color: (hasTotalIngresos && hasTotalDescuentos)
                              ? Colors.teal.withValues(alpha: 0.08)
                              : Colors.transparent,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _sectionBadge('TOTAL INGRESOS', hasTotalIngresos),
                            _sectionBadge('TOTAL DESCUENTO', hasTotalDescuentos),
                          ],
                        ),
                      ),
                    ),

                    // ── Zona 6: QR (8% alto) ──────────────────────────────
                    _buildSectionHeader(
                      title: 'QR / MENSAJE MINEDU',
                      isDetected: true,
                      flex: 8,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required bool isDetected,
    required int flex,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            color: isDetected ? Colors.teal.withValues(alpha: 0.5) : Colors.white12,
          ),
          color: isDetected ? Colors.teal.withValues(alpha: 0.05) : Colors.transparent,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Align(
          alignment: Alignment.centerLeft,
          child: _sectionBadge(title, isDetected),
        ),
      ),
    );
  }

  Widget _colGuide(String title, bool ok) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10),
        ),
        padding: const EdgeInsets.all(2),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ok ? Colors.tealAccent : Colors.white30,
              fontSize: 8,
              fontWeight: ok ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionBadge(String label, bool ok) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: ok ? Colors.teal : Colors.black45,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.crop_free_rounded,
            color: ok ? Colors.white : Colors.white54,
            size: 10,
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              color: ok ? Colors.white : Colors.white70,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
