import 'package:flutter/material.dart';

import '../../domain/boleta_priority_evaluator.dart';

enum _TipoLinea { normal, resta, subtotal }

class _LineaDesglose {
  final String label;
  final double monto;
  final String? detalle;
  final _TipoLinea tipo;

  const _LineaDesglose(this.label, this.monto, {this.detalle, this.tipo = _TipoLinea.normal});
}

/// Resumen de la evaluación de liquidez: tarjeta "Cuota máxima / Ya paga / Disponible",
/// situación de la boleta y el desglose "Cómo se calculó".
class EvaluacionDesglose extends StatefulWidget {
  final double cuotaMaxima;
  final double yaPaga;
  final double disponible;
  final String? situacion;
  final List<_LineaDesglose> _lineas;

  const EvaluacionDesglose._({
    required this.cuotaMaxima,
    required this.yaPaga,
    required this.disponible,
    required this.situacion,
    required List<_LineaDesglose> lineas,
  }) : _lineas = lineas;

  /// Desglose a partir de la evaluación por prioridad (boleta QR / PDF).
  factory EvaluacionDesglose.prioridad(BoletaEvaluationResult r, {String? situacion}) {
    final bool restaPosteriores = r.restarDescuentosIgnorados;
    return EvaluacionDesglose._(
      cuotaMaxima: r.cuotaMaximaCooperativa,
      yaPaga: r.descuentoMultipleCB,
      disponible: r.liquidezDisponible,
      situacion: situacion,
      lineas: [
        _LineaDesglose('Total de ingresos', r.totalIngresos),
        _LineaDesglose('Ingresos no permanentes', r.ingresosExcluidosMonto,
            detalle: _detalle(r.ingresosExcluidosDetalle), tipo: _TipoLinea.resta),
        _LineaDesglose('Ingresos válidos', r.ingresosValidos, tipo: _TipoLinea.subtotal),
        _LineaDesglose('Descuentos de ley', r.descuentosLeyMonto,
            detalle: _detalle(r.descuentosLeyDetalle), tipo: _TipoLinea.resta),
        _LineaDesglose('Neto tras descuentos de ley', r.ingresoNetoTrasLey, tipo: _TipoLinea.subtotal),
        _LineaDesglose('Capacidad (50 %)', r.capacidadBase),
        _LineaDesglose('Descuentos antes del CB (tienen prioridad)', r.descuentosPreviosNoLeyMonto,
            detalle: _detalle(r.descuentosPreviosNoLeyDetalle), tipo: _TipoLinea.resta),
        _LineaDesglose(
          restaPosteriores ? 'Descuentos después del CB (se restan)' : 'Descuentos después del CB (no se restan)',
          r.descuentosIgnoradosMonto,
          detalle: _detalle(r.descuentosIgnoradosDetalle),
          tipo: restaPosteriores ? _TipoLinea.resta : _TipoLinea.normal,
        ),
        _LineaDesglose('Cuota máxima para la cooperativa', r.cuotaMaximaCooperativa, tipo: _TipoLinea.subtotal),
        _LineaDesglose('Descuento CB actual en la boleta', r.descuentoMultipleCB,
            detalle: r.descuentoMultipleCB > 0 ? '${r.conceptoMultipleCB} ${formatSoles(r.descuentoMultipleCB)}' : null,
            tipo: _TipoLinea.resta),
        _LineaDesglose('Disponible para nueva cuota', r.liquidezDisponible, tipo: _TipoLinea.subtotal),
      ],
    );
  }

  /// Desglose del cálculo tradicional (montos ingresados a mano).
  factory EvaluacionDesglose.tradicional({
    required double totalIngreso,
    required double montoNoAfecto,
    required double totalDescuento,
    required double descuentoMultiplecb,
  }) {
    final double ingresoValido = (totalIngreso - montoNoAfecto).clamp(0.0, double.infinity);
    final double capacidad = ingresoValido / 2;
    final double otros = (totalDescuento - descuentoMultiplecb).clamp(0.0, double.infinity);
    final double cuotaMaxima = capacidad - otros;
    final double disponible = cuotaMaxima - descuentoMultiplecb;
    return EvaluacionDesglose._(
      cuotaMaxima: cuotaMaxima,
      yaPaga: descuentoMultiplecb,
      disponible: disponible,
      situacion: null,
      lineas: [
        _LineaDesglose('Total de ingresos', totalIngreso),
        _LineaDesglose('Monto no afecto', montoNoAfecto, tipo: _TipoLinea.resta),
        _LineaDesglose('Ingresos válidos', ingresoValido, tipo: _TipoLinea.subtotal),
        _LineaDesglose('Capacidad (50 %)', capacidad),
        _LineaDesglose('Otros descuentos de la boleta', otros, tipo: _TipoLinea.resta),
        _LineaDesglose('Cuota máxima para la cooperativa', cuotaMaxima, tipo: _TipoLinea.subtotal),
        _LineaDesglose('Descuento CB actual en la boleta', descuentoMultiplecb, tipo: _TipoLinea.resta),
        _LineaDesglose('Disponible para nueva cuota', disponible, tipo: _TipoLinea.subtotal),
      ],
    );
  }

  static String? _detalle(List<BoletaEvaluationItem> items) {
    if (items.isEmpty) return null;
    return items.map((e) => '${e.concepto} ${formatSoles(e.monto)}').join('  ');
  }

  /// Formato "S/ 1,137.71".
  static String formatSoles(double v) {
    final bool neg = v < 0;
    final String fixed = v.abs().toStringAsFixed(2);
    final String entero = fixed.substring(0, fixed.length - 3);
    final String dec = fixed.substring(fixed.length - 3);
    final buf = StringBuffer();
    for (int i = 0; i < entero.length; i++) {
      if (i > 0 && (entero.length - i) % 3 == 0) buf.write(',');
      buf.write(entero[i]);
    }
    return '${neg ? '- ' : ''}S/ $buf$dec';
  }

  @override
  State<EvaluacionDesglose> createState() => _EvaluacionDesgloseState();
}

class _EvaluacionDesgloseState extends State<EvaluacionDesglose> {
  bool _expandido = true;

  static const Color _verde = Color(0xFF059669);
  static const Color _verdeClaro = Color(0xFFA7F3D0);
  static const Color _gris = Color(0xFF64748B);
  static const Color _ambar = Color(0xFFB45309);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final bool sinDisponible = widget.disponible <= 0;
    final double fraccion = widget.cuotaMaxima > 0
        ? (widget.yaPaga / widget.cuotaMaxima).clamp(0.0, 1.0)
        : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Tarjeta resumen
        Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _columnaResumen('Cuota máxima', widget.cuotaMaxima, onSurface),
                  _columnaResumen('Ya paga', widget.yaPaga, onSurface),
                  _columnaResumen('Disponible', widget.disponible, sinDisponible ? Colors.redAccent : _verde),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 7,
                  child: Row(
                    children: [
                      if (fraccion > 0) Expanded(flex: (fraccion * 1000).round(), child: Container(color: _gris)),
                      if (fraccion < 1)
                        Expanded(
                          flex: ((1 - fraccion) * 1000).round(),
                          child: Container(color: _verdeClaro),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        if (widget.situacion != null && widget.situacion!.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 18, color: _ambar),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Situación en la boleta: ${widget.situacion!.trim()}.',
                  style: const TextStyle(color: _ambar, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 8),
        InkWell(
          onTap: () => setState(() => _expandido = !_expandido),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(_expandido ? Icons.expand_more_rounded : Icons.chevron_right_rounded, size: 20, color: _verde),
                const SizedBox(width: 4),
                const Text('Cómo se calculó',
                    style: TextStyle(color: _verde, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),

        if (_expandido)
          for (final l in widget._lineas) _fila(l, theme),
      ],
    );
  }

  Widget _columnaResumen(String titulo, double monto, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(titulo,
              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(EvaluacionDesglose.formatSoles(monto),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          ),
        ],
      ),
    );
  }

  Widget _fila(_LineaDesglose l, ThemeData theme) {
    final onSurface = theme.colorScheme.onSurface;
    final bool sub = l.tipo == _TipoLinea.subtotal;
    final String valor = (l.tipo == _TipoLinea.resta && l.monto > 0)
        ? '– ${EvaluacionDesglose.formatSoles(l.monto)}'
        : EvaluacionDesglose.formatSoles(l.monto);
    final style = TextStyle(
      fontSize: 12.5,
      fontWeight: sub ? FontWeight.bold : FontWeight.normal,
      color: onSurface,
    );

    return Container(
      decoration: sub ? BoxDecoration(border: Border(top: BorderSide(color: theme.dividerColor))) : null,
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(l.label, style: style)),
              const SizedBox(width: 8),
              Text(valor, style: style),
            ],
          ),
          if (l.detalle != null)
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(l.detalle!, style: TextStyle(fontSize: 10, color: onSurface.withValues(alpha: 0.6))),
            ),
        ],
      ),
    );
  }
}
