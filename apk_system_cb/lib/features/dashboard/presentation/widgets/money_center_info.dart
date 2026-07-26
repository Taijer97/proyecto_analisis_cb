import 'package:flutter/material.dart';

class MoneyCenterInfo extends StatelessWidget {
  final double debt;
  final double total;
  final double progress;

  const MoneyCenterInfo({
    super.key,
    required this.debt,
    required this.total,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).toStringAsFixed(0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Restante',
          style: TextStyle(
            color: Color(0xFF64748B),
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'S/. ${debt.toStringAsFixed(0)}',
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
          'Total: S/. ${total.toStringAsFixed(0)}',
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}
