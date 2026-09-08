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

  Color _getStatusColor() {
    if (progress < 0.25) {
      return Colors.redAccent;
    } else if (progress < 0.50) {
      return const Color(0xFFF59E0B);
    } else {
      return const Color(0xFF10B981);
    }
  }

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).toStringAsFixed(0);
    final statusColor = _getStatusColor();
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
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$percent%',
          style: TextStyle(
            color: statusColor,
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
