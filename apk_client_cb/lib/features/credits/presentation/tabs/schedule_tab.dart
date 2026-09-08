import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/credit_models.dart';

class ScheduleTab extends StatefulWidget {
  final List<CreditAccount> credits;

  const ScheduleTab({super.key, required this.credits});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  String _filter = 'TODAS'; // TODAS, COBRADAS (AZUL), NO COBRADAS (NEGRO), FALTANTES (VERDE)
  int _selectedCreditIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.credits.isEmpty) {
      return const Center(child: Text('No hay cronograma disponible', style: TextStyle(color: Colors.white54)));
    }

    if (_selectedCreditIndex >= widget.credits.length) {
      _selectedCreditIndex = 0;
    }

    final credit = widget.credits[_selectedCreditIndex];
    final cronograma = credit.cronograma;

    final filteredList = cronograma.where((item) {
      if (_filter == 'COBRADAS') return item.esPagado;
      if (_filter == 'NO COBRADAS') return item.esNoCobrada;
      if (_filter == 'FALTANTES') return item.esFaltante;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header & Selector si hay más de 1 crédito
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cronograma de Cuotas',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Contrato ${credit.numeroContrato}',
                  style: const TextStyle(color: AppTheme.primaryCyan, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.emeraldGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.emeraldGreen),
              ),
              child: Text(
                '${credit.cuotasPagadas}/${credit.cuotasTotales} Cobradas',
                style: const TextStyle(color: AppTheme.emeraldGreen, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Selector de Crédito si existen varios
        if (widget.credits.length > 1) ...[
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.credits.length,
              itemBuilder: (context, index) {
                final isSel = index == _selectedCreditIndex;
                final c = widget.credits[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('Contrato #${c.numeroContrato}'),
                    selected: isSel,
                    selectedColor: AppTheme.primaryCyan,
                    backgroundColor: const Color(0xFF1E293B),
                    labelStyle: TextStyle(
                      color: isSel ? Colors.black : Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _selectedCreditIndex = index),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Filter Chips (Jamuywasi colors: Azul, Negro, Verde)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('TODAS', 'TODAS'),
              _buildFilterChip('COBRADAS', 'COBRADAS (AZUL)', color: AppTheme.primaryCyan),
              _buildFilterChip('NO COBRADAS', 'NO COBRADAS (NEGRO)', color: const Color(0xFF94A3B8)),
              _buildFilterChip('FALTANTES', 'FALTANTES (VERDE)', color: AppTheme.emeraldGreen),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (filteredList.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            child: const Center(
              child: Text('No hay cuotas registradas en este filtro', style: TextStyle(color: Colors.white38)),
            ),
          )
        else
          ...filteredList.map((item) => _buildScheduleTile(item)),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label, {Color? color}) {
    final isSelected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: color ?? AppTheme.primaryCyan,
        backgroundColor: const Color(0xFF1E293B),
        labelStyle: TextStyle(
          color: isSelected ? Colors.black : (color ?? Colors.white70),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }

  Widget _buildScheduleTile(PaymentScheduleItem item) {
    final isCobrada = item.esPagado;
    final isNoCobrada = item.esNoCobrada;
    final isMora = item.esEnMora;

    Color badgeColor = AppTheme.emeraldGreen; // Faltante
    String estadoTexto = 'FALTANTE';
    String descTexto = 'Cuota pendiente de vencer';

    if (isCobrada) {
      badgeColor = AppTheme.primaryCyan; // Azul en Jamuywasi
      estadoTexto = 'COBRADA';
      descTexto = 'Cuota cobrada y descontada por planilla';
    } else if (isNoCobrada) {
      badgeColor = const Color(0xFF94A3B8); // Negro / Slate Gray en Jamuywasi
      estadoTexto = 'NO COBRADA';
      descTexto = 'No cobrada (Descontado S/ 0.00 por planilla)';
    } else if (isMora) {
      badgeColor = AppTheme.roseRed;
      estadoTexto = 'EN MORA';
      descTexto = 'Cuota vencida';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          // Cuota Number Badge
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
            ),
            child: Center(
              child: Text(
                '#${item.numeroCuota}',
                style: TextStyle(color: badgeColor, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Date & Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Cuota ${item.numeroCuota}',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        estadoTexto,
                        style: TextStyle(color: badgeColor, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Vencimiento: ${item.fechaVencimiento}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  descTexto,
                  style: TextStyle(color: badgeColor.withValues(alpha: 0.9), fontSize: 10),
                ),
              ],
            ),
          ),

          // Amount
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'S/ ${item.montoCuota.toStringAsFixed(2)}',
                style: TextStyle(
                  color: isCobrada ? AppTheme.primaryCyan : (isNoCobrada ? Colors.white54 : Colors.white),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isCobrada)
                const Icon(Icons.check_circle_rounded, color: AppTheme.primaryCyan, size: 16),
              if (isNoCobrada)
                const Icon(Icons.remove_circle_outline_rounded, color: Color(0xFF94A3B8), size: 16),
            ],
          ),
        ],
      ),
    );
  }
}
