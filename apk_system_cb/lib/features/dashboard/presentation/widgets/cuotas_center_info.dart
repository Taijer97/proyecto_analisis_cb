import 'package:flutter/material.dart';

class CuotasCenterInfo extends StatelessWidget {
  final int pagadas;
  final int totales;
  final int alertas;
  final double progress;

  const CuotasCenterInfo({
    super.key,
    required this.pagadas,
    required this.totales,
    required this.alertas,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).toStringAsFixed(0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Cuotas',
          style: TextStyle(
            color: Color(0xFF64748B),
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$pagadas / $totales',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$percent%',
          style: const TextStyle(
            color: const Color(0xFF1691D5),
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$alertas Alerta' + (alertas != 1 ? 's' : ''),
          style: TextStyle(
            color: alertas > 0 ? Colors.amberAccent : const Color(0xFF64748B),
            fontSize: 9,
            fontWeight: alertas > 0 ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
