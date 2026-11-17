// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// Mobile tab builder methods for _DashboardScreenState.
extension DashboardTabsMobile on _DashboardScreenState {
  Widget _buildActiveTabContent() {
    switch (_currentTab) {
      case 0:
        return _buildInicioTab();
      case 1:
        return _buildVerTab();
      case 2:
        return _buildAnalysisTab();
      case 3:
        return _buildSettingsTab();
      case 4:
        return _buildProfileTab();
      default:
        return _buildInicioTab();
    }
  }



  // --- TAB 1: INICIO (Owner and Credit List) ---
  Widget _buildInicioTab() {
    if (_searchResults == null || _searchResults!.isEmpty) {
      return const SizedBox.shrink();
    }

    final String clientName;
    final String nombresCli = _clientInfo?['nombres']?.toString() ?? '';
    final String apellidosCli = _clientInfo?['apellidos']?.toString() ?? '';
    if (_clientInfo != null && nombresCli.isNotEmpty && !nombresCli.startsWith('Cliente')) {
      clientName = '$nombresCli $apellidosCli'.trim();
    } else if (_ugelData != null) {
      clientName = '${_ugelData!['nombres'] ?? ''} ${_ugelData!['apellido_paterno'] ?? ''} ${_ugelData!['apellido_materno'] ?? ''}'.trim();
    } else {
      clientName = _clientInfo != null
          ? '$nombresCli $apellidosCli'.trim()
          : 'Cliente Registrado';
    }
    final clientDni = _clientInfo?['dni'] ?? _dniSearchController.text.trim();
    final firstCredit = _searchResults!.first;
    final String codigoModular = firstCredit['codigo_modular'] ?? firstCredit['numero_contrato'] ?? 'N/A';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Propietario Card
        Builder(
          builder: (context) {
            final String ceseStr = _ugelData?['fecha_cese']?.toString() ?? '';
            final String tipser = _ugelData?['tipser']?.toString().toUpperCase() ?? '';
            final String estadoLaboral;
            Color estadoColor;
            if (_ugelData == null) {
              estadoLaboral = 'Sin Contrato';
              estadoColor = Colors.redAccent;
            } else if (tipser.contains('CONTRATADO') || ceseStr.contains('2026')) {
              estadoLaboral = 'Contratado';
              estadoColor = const Color(0xFF1691D5);
            } else if (tipser.contains('NOMBRADO')) {
              // Specifically Nombrado
              estadoLaboral = 'Nombrado';
              estadoColor = Colors.teal;
            } else if (tipser.isEmpty && ceseStr.isEmpty) {
              // Missing contract type information
              estadoLaboral = 'Sin Especificar';
              estadoColor = Colors.orangeAccent;
            } else {
              // Default fallback
              estadoLaboral = 'Nombrado';
              estadoColor = Colors.teal;
            }

            final double bruto = _ugelData != null ? _toDouble(_ugelData!['bruto']) : 0.0;
            final double liquido = _ugelData != null ? _toDouble(_ugelData!['liquido']) : 0.0;
            final double descuentoCalculado = (bruto - liquido).clamp(0.0, double.infinity);

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1691D5).withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person_pin_rounded, color: Color(0xFF1691D5), size: 30),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clientName,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.badge_outlined, size: 12, color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B))),
                                SizedBox(width: 4),
                                Text(
                                  'DNI: $clientDni',
                                  style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11),
                                ),
                                SizedBox(width: 12),
                                Icon(Icons.folder_shared_outlined, size: 12, color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B))),
                                SizedBox(width: 4),
                                Text(
                                  'Mod: $codigoModular',
                                  style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Divider(color: Theme.of(context).dividerColor, height: 20),
                  Row(
                    children: [
                      Text(
                        'Estado Lab: ',
                        style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: estadoColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: estadoColor.withOpacity(0.4), width: 0.8),
                        ),
                        child: Text(
                          estadoLaboral,
                          style: TextStyle(color: estadoColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (_ugelData != null) ...[
                        SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(Icons.school_outlined, size: 12, color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B))),
                              SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'IIEE: ${_ugelData!['iiee'] ?? 'N/A'}',
                                  style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (_ugelData != null) ...[
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ingreso Bruto:', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                              SizedBox(height: 2),
                              Text(
                                'S/. ${bruto.toStringAsFixed(2)}',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Desc. Planilla (Calc):', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                              SizedBox(height: 2),
                              Text(
                                'S/. ${descuentoCalculado.toStringAsFixed(2)}',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        
        _buildPendingLoansSection(),
        
        SizedBox(height: 20),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CRÉDITOS VIGENTES:',
              style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1691D5).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Total: ${_searchResults!.length}',
                style: TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        
        SizedBox(height: 12),

        // List of found credits
        ..._searchResults!.map((c) {
          final Map<String, dynamic> cMap = c is Map<String, dynamic> ? c : Map<String, dynamic>.from(c as Map);
          final double total = _toDouble(cMap['monto_total'] ?? cMap['credito']?['monto_total']);
          final double debt = _toDouble(cMap['deuda_total'] ?? cMap['credito']?['deuda_total']);
          final String status = cMap['estado']?.toString() ?? cMap['credito']?['estado']?.toString() ?? 'PENDIENTE';
          final String convenio = cMap['convenio']?.toString() ?? cMap['credito']?['convenio']?.toString() ?? 'CP';
          
          final double cuotaMensual = _getMostFrequentMonthlyQuota(cMap);
          
          final bool isSelected = _creditData != null && _creditData!['id'] == c['id'];

          Color badgeColor;
          if (status.toUpperCase() == 'PENDIENTE') {
            badgeColor = const Color(0xFF1691D5);
          } else if (status.toUpperCase() == 'CANCELADO' || status.toUpperCase() == 'PAGADO') {
            badgeColor = Colors.teal;
          } else {
            badgeColor = Colors.amber;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? const Color(0xFF1691D5) : Theme.of(context).dividerColor,
                width: isSelected ? 2.0 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _creditData = Map<String, dynamic>.from(c);
                      _currentTab = 1; // Go to "Ver" tab
                      _tabKey++;
                    });
                    CustomAlert.show(
                      context,
                      title: c['id'] == 0 ? 'Cliente Seleccionado' : 'Crédito Seleccionado',
                      message: c['id'] == 0
                          ? 'Listo para evaluar y simular crédito para este cliente.'
                          : 'Crédito ID ${c['id']} seleccionado.',
                      type: AlertType.info,
                      icon: Icons.check_circle_outline_rounded,
                      duration: const Duration(seconds: 2),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_rounded, 
                                  color: isSelected ? Color(0xFF1691D5) : (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), 
                                  size: 18
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Crédito ID: ${c['id'] == 0 ? "NUEVO CLIENTE" : c['id']}',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Tooltip(
                                  message: 'Copiar reporte detallado',
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () {
                                        _copyCreditToClipboard(cMap);
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.all(6.0),
                                        child: Icon(
                                          Icons.copy_all_rounded,
                                          color: Color(0xFF1691D5),
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: badgeColor.withOpacity(0.4), width: 1),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(color: badgeColor, fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Divider(color: Theme.of(context).dividerColor, height: 20),
                        
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Monto Total:', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                                  SizedBox(height: 2),
                                  Text(
                                    'S/. ${total.toStringAsFixed(2)}',
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Deuda Pendiente:', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                                  SizedBox(height: 2),
                                  Text(
                                    'S/. ${debt.toStringAsFixed(2)}',
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Cuota Mensual:', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                                  SizedBox(height: 2),
                                  Text(
                                    'S/. ${cuotaMensual.toStringAsFixed(2)}',
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Convenio:', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                                  SizedBox(height: 2),
                                  Text(
                                    convenio,
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF1691D5).withOpacity(0.08) : Theme.of(context).dividerColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isSelected ? Icons.check_circle_outline_rounded : Icons.arrow_forward_rounded,
                                color: isSelected ? Color(0xFF1691D5) : (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)),
                                size: 14,
                              ),
                              SizedBox(width: 6),
                              Text(
                                isSelected ? 'CRÉDITO ACTIVO (TOCA PARA VER)' : 'TOCA PARA SELECCIONAR Y VER DETALLES',
                                style: TextStyle(
                                  color: isSelected ? Color(0xFF1691D5) : (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  // --- TAB 2: VER (Resumen de Crédito + Historial Integrado) ---
  Widget _buildVerTab() {
    if (_creditData == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.visibility_off_outlined, size: 48, color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B))),
              const SizedBox(height: 12),
              Text(
                'Selecciona un crédito en la pestaña Inicio\npara ver su resumen e historial.',
                style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final double total = _toDouble(_creditData!['monto_total'] ?? _creditData!['credito']?['monto_total']);
    final double debt = _toDouble(_creditData!['deuda_total'] ?? _creditData!['credito']?['deuda_total']);
    final double cuotaMensual = _getMostFrequentMonthlyQuota(_creditData);
    final double paid = (total - debt).clamp(0.0, total > 0 ? total : double.infinity);
    final resumen = _creditData!['resumen_cuotas'] as Map<String, dynamic>? ?? {};
    final int pagadas = _toInt(resumen['cuotas_pagadas_azul']);
    final int alertas = _toInt(resumen['cuotas_no_cobradas_negro']);
    final int faltantes = _toInt(resumen['cuotas_faltantes_verde']);
    final int totales = _toInt(_creditData!['numero_cuotas'] ?? _creditData!['credito']?['numero_cuotas'], _toInt(resumen['total_cuotas'], 12));

    final double progressMoney = total <= 0 ? 0.0 : (paid / total).clamp(0.0, 1.0);
    final double progressCuotas = totales <= 0 ? 0.0 : (pagadas / totales).clamp(0.0, 1.0);

    final List cuotas = _creditData!['historial_cuotas'] ?? [];

    // Group cuotas by year for Almanac section
    final Map<int, List<dynamic>> cuotasByYear = {};
    for (var c in cuotas) {
      final int year = c['anio'] ?? DateTime.now().year;
      cuotasByYear.putIfAbsent(year, () => []).add(c);
    }
    final sortedYears = cuotasByYear.keys.toList()..sort((a, b) => a.compareTo(b));

    // Calculate Pending Loans totals
    double totalCuotaPendientes = 0.0;
    double totalDeudaPendientes = 0.0;
    int cantidadPendientes = 0;

    if (_pendingLoans != null && _pendingLoans!.isNotEmpty) {
      for (final loan in _pendingLoans!) {
        final Map<String, dynamic> lMap = loan is Map<String, dynamic> ? loan : Map<String, dynamic>.from(loan as Map);
        totalCuotaPendientes += _toDouble(lMap['cuota_mensual'] ?? lMap['monthlyInstallment']);
        totalDeudaPendientes += _toDouble(lMap['saldo_pendiente'] ?? lMap['remainingBalance']);
      }
      cantidadPendientes = _pendingLoans!.length;
    }

    final double cuotaTotalCombinada = cuotaMensual + totalCuotaPendientes;
    final double deudaTotalCombinada = debt + totalDeudaPendientes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Resumen de Crédito Card
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: const Color(0xFF1691D5).withValues(alpha: 0.05), blurRadius: 10, spreadRadius: 1),
            ],
          ),
          child: Column(
            children: [
              Text('Resumen de Crédito', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Gauge 1: Money
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: 140,
                        height: 140,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: progressMoney),
                              duration: const Duration(milliseconds: 800),
                              builder: (_, value, __) {
                                return CustomPaint(
                                  size: const Size(140, 140),
                                  painter: ArcProgressPainter(
                                    progress: value,
                                    backgroundColor: Theme.of(context).dividerColor,
                                    strokeWidth: 8.0,
                                  ),
                                );
                              },
                            ),
                            MoneyCenterInfo(
                              debt: debt,
                              total: total,
                              progress: progressMoney,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Gauge 2: Cuotas
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: 140,
                        height: 140,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: progressCuotas),
                              duration: const Duration(milliseconds: 800),
                              builder: (_, value, __) {
                                return CustomPaint(
                                  size: const Size(140, 140),
                                  painter: ArcProgressPainter(
                                    progress: value,
                                    backgroundColor: Theme.of(context).dividerColor,
                                    strokeWidth: 8.0,
                                  ),
                                );
                              },
                            ),
                            CuotasCenterInfo(
                              pagadas: pagadas,
                              totales: totales,
                              alertas: alertas,
                              progress: progressCuotas,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF10B981)),
                  ),
                  const SizedBox(width: 4),
                  Text('$pagadas Cobradas', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 10)),
                  const SizedBox(width: 10),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent),
                  ),
                  const SizedBox(width: 4),
                  Text('$alertas Alertas', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 10)),
                  const SizedBox(width: 10),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF334155)),
                  ),
                  const SizedBox(width: 4),
                  Text('$faltantes Pendientes', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 10)),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),

        // Status Indicators Row
        Row(
          children: [
            Expanded(
              child: _buildBadgeCard('Estado del Crédito', _creditData!['estado'] ?? 'Activo', Colors.greenAccent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBadgeCard('Tus Cuotas', '$pagadas/$totales Completadas', const Color(0xFF1691D5)),
            ),
          ],
        ),
        
        const SizedBox(height: 16),

        // Combined Credit & Pending Loans Summary Card (Simplified)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RESUMEN DE CUOTAS Y DEUDA',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (cantidadPendientes > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '+$cantidadPendientes préstamos pend.',
                        style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (cantidadPendientes == 0) ...[
                _buildModalDataRow('Cuota Mensual:', 'S/. ${cuotaMensual.toStringAsFixed(2)}'),
                const SizedBox(height: 4),
                _buildModalDataRow('Deuda Pendiente:', 'S/. ${debt.toStringAsFixed(2)}'),
              ] else ...[
                _buildModalDataRow('Cuota Crédito Base:', 'S/. ${cuotaMensual.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('(+) Cuota Préstamos Pendientes:', style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                    Text('S/. ${totalCuotaPendientes.toStringAsFixed(2)}', style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 6),
                Divider(color: Theme.of(context).dividerColor, height: 1),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('(=) CUOTA TOTAL COMBINADA:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold)),
                    Text(
                      'S/. ${cuotaTotalCombinada.toStringAsFixed(2)}',
                      style: const TextStyle(color: Color(0xFF1691D5), fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _buildModalDataRow('(=) DEUDA TOTAL COMBINADA:', 'S/. ${deudaTotalCombinada.toStringAsFixed(2)}'),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Calendar Row of Cuotas
        Text('Calendario de Cuotas', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 64,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: cuotas.length,
            itemBuilder: (context, index) {
              final item = cuotas[index];
              final num cuotaNum = item['numero'];
              final String color = item['color'];

              Color blockColor;
              IconData icon;
              if (color == 'AZUL') {
                blockColor = const Color(0xFF10B981);
                icon = Icons.check_circle_outline;
              } else if (color == 'NEGRO') {
                blockColor = Colors.redAccent;
                icon = Icons.cancel_outlined;
              } else {
                blockColor = const Color(0xFF2C3545);
                icon = Icons.circle_outlined;
              }

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    CustomAlert.show(
                      context,
                      title: 'Estado de Cuota',
                      message: 'Cuota $cuotaNum — ${color == "AZUL" ? "Cobrada" : color == "NEGRO" ? "No cobrada" : "Pendiente"}',
                      type: AlertType.info,
                      icon: icon,
                      duration: const Duration(seconds: 2),
                    );
                  },
                  child: Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: blockColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: blockColor.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: blockColor, size: 16),
                        const SizedBox(height: 4),
                        Text(
                          'N°$cuotaNum',
                          style: TextStyle(color: blockColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        // Integrated Pagos e Historial (Almanac layout by year)
        Text('Pagos e Historial (Almanaque)', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        ...sortedYears.map((year) {
          final yearCuotas = cuotasByYear[year]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  '$year:',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: yearCuotas.map((item) {
                  final String color = item['color'];
                  final int monthNum = item['mes'] ?? 1;
                  final String monthAbbr = _getMonthAbbr(monthNum);

                  Color blockColor;
                  IconData? icon;
                  if (color == 'AZUL') {
                    blockColor = const Color(0xFF10B981);
                    icon = Icons.check;
                  } else if (color == 'NEGRO') {
                    blockColor = Colors.redAccent;
                    icon = Icons.close;
                  } else {
                    blockColor = const Color(0xFF334155);
                    icon = null;
                  }

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        CustomAlert.show(
                          context,
                          title: 'Historial Mensual',
                          message: '$monthAbbr ${item["anio"]} — ${color == "AZUL" ? "Cobrada" : color == "NEGRO" ? "No cobrada" : "Pendiente"}',
                          type: AlertType.info,
                          icon: Icons.calendar_month_rounded,
                          duration: const Duration(seconds: 2),
                        );
                      },
                      child: Container(
                        width: 76,
                        height: 52,
                        decoration: BoxDecoration(
                          color: blockColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: blockColor.withValues(alpha: 0.4), width: 1.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              monthAbbr,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            if (icon != null) ...[
                              const SizedBox(height: 2),
                              Icon(icon, color: blockColor, size: 12),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],
          );
        }).toList(),

        const SizedBox(height: 20),

        // Movements / Payments List
        Text('Movimientos Recientes', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),

        Builder(
          builder: (context) {
            final List movements = cuotas.where((c) => c['color'] == 'AZUL' || c['color'] == 'NEGRO' || c['estado'] == 'NO_COBRADA').toList();
            
            if (movements.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Center(
                  child: Text('No hay movimientos registrados en esta cuenta.', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 12)),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: movements.length,
              itemBuilder: (context, index) {
                final item = movements[index];
                final int number = _toInt(item['numero']);
                
                final double montoBase = _toDouble(item['monto'] ?? item['monto_cuota'] ?? item['cuota']);
                final double montoPagado = _toDouble(item['monto_pagado'] ?? item['monto_cobrado']);
                final double value = (montoPagado == 0) ? montoBase : montoPagado;

                final String dateRaw = item['fecha_vencimiento'] ?? item['fecha_pago'] ?? '';
                final String date = dateRaw.length >= 10 ? dateRaw.substring(0, 10) : dateRaw;
                final String color = item['color'] ?? '';
                
                final bool isMissed = color == 'NEGRO' || item['estado'] == 'NO_COBRADA';

                Color stateColor = isMissed ? Colors.redAccent : const Color(0xFF10B981);
                IconData stateIcon = isMissed ? Icons.warning_amber_rounded : Icons.check_circle_rounded;
                String title = isMissed ? 'NO COBRADO — Cuota $number' : 'COBRADO — Cuota $number';

                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 250 + (index * 60).clamp(0, 400)),
                  curve: Curves.easeOut,
                  builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: stateColor.withValues(alpha: 0.12)),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {},
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: stateColor.withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(stateIcon, color: stateColor, size: 18),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: TextStyle(
                                          color: isMissed ? Colors.redAccent : Theme.of(context).colorScheme.onSurface,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          decoration: isMissed ? TextDecoration.lineThrough : null,
                                        ),
                                      ),
                                      Text(
                                        isMissed ? 'Venció: $date' : 'Procesado: $date',
                                        style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: stateColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'S/. ${value.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: stateColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }
        ),

        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _currentTab = 2;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1691D5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
          ),
          icon: const Icon(Icons.analytics_rounded, size: 20),
          label: const Text(
            'IR A ANÁLISIS DE CRÉDITO',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
          ),
        ),
      ],
    );
  }

  // --- TAB 3: ANÁLISIS DE CRÉDITO ---
  Widget _buildAnalysisTab() {
    if (_creditData == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.analytics_outlined, size: 48, color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B))),
              const SizedBox(height: 12),
              Text(
                'Selecciona un crédito en la pestaña Inicio\npara realizar el análisis de liquidez y simulación.',
                style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final double cuotaMensual = _getMostFrequentMonthlyQuota(_creditData);
    final double deudaTotal = _toDouble(_creditData!['deuda_total'] ?? _creditData!['credito']?['deuda_total']);

    double totalCuotaPendientes = 0.0;
    double totalDeudaPendientes = 0.0;
    int cantidadPendientes = 0;

    if (_pendingLoans != null && _pendingLoans!.isNotEmpty) {
      for (final loan in _pendingLoans!) {
        final Map<String, dynamic> lMap = loan is Map<String, dynamic> ? loan : Map<String, dynamic>.from(loan as Map);
        totalCuotaPendientes += _toDouble(lMap['cuota_mensual'] ?? lMap['monthlyInstallment']);
        totalDeudaPendientes += _toDouble(lMap['saldo_pendiente'] ?? lMap['remainingBalance']);
      }
      cantidadPendientes = _pendingLoans!.length;
    }

    final double cuotaTotalCombinada = cuotaMensual + totalCuotaPendientes;
    final double deudaTotalCombinada = deudaTotal + totalDeudaPendientes;

    // Auto-fill from QR boleta (highest priority) or backend UGEL data
    final boletaQr = ref.read(boletaQrProvider);
    if (boletaQr != null) {
      _ingresoController.text = boletaQr.totalIngresos.toStringAsFixed(2);
      _descuentoController.text = boletaQr.totalDescuentos.toStringAsFixed(2);
      if (boletaQr.montoNoAfecto > 0) {
        _montoNoAfectoController.text = boletaQr.montoNoAfecto.toStringAsFixed(2);
      }
      if (boletaQr.descuentoCb > 0) {
        _descuentoCbController.text = boletaQr.descuentoCb.toStringAsFixed(2);
      } else if (cuotaTotalCombinada > 0 && _descuentoCbController.text.isEmpty) {
        _descuentoCbController.text = cuotaTotalCombinada.toStringAsFixed(2);
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(boletaQrProvider) != null) {
          ref.read(boletaQrProvider.notifier).clear();
        }
      });
    } else if (_ingresoController.text.isEmpty && _ugelData != null) {
      final double bruto = _toDouble(_ugelData!['bruto']);
      final double liquido = _toDouble(_ugelData!['liquido']);
      if (bruto > 0) {
        _ingresoController.text = bruto.toStringAsFixed(2);
      }
      final double descPlanilla = (bruto - liquido).clamp(0.0, double.infinity);
      if (descPlanilla > 0) {
        _descuentoController.text = descPlanilla.toStringAsFixed(2);
      }
      if (cuotaTotalCombinada > 0 && _descuentoCbController.text.isEmpty) {
        _descuentoCbController.text = cuotaTotalCombinada.toStringAsFixed(2);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Análisis de Crédito & Liquidez',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
        ),
        const SizedBox(height: 12),

        // Streamlined Credit Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.3), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RESUMEN DE CUOTAS Y DEUDA',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  if (cantidadPendientes > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '+$cantidadPendientes préstamos pend.',
                        style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (cantidadPendientes == 0) ...[
                _buildModalDataRow('Cuota Mensual:', 'S/. ${cuotaMensual.toStringAsFixed(2)}'),
                const SizedBox(height: 4),
                _buildModalDataRow('Deuda Pendiente:', 'S/. ${deudaTotal.toStringAsFixed(2)}'),
              ] else ...[
                _buildModalDataRow('Cuota Crédito Base:', 'S/. ${cuotaMensual.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('(+) Cuota Préstamos Pendientes:', style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                    Text('S/. ${totalCuotaPendientes.toStringAsFixed(2)}', style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 6),
                Divider(color: Theme.of(context).dividerColor, height: 1),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('(=) CUOTA TOTAL COMBINADA:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold)),
                    Text(
                      'S/. ${cuotaTotalCombinada.toStringAsFixed(2)}',
                      style: const TextStyle(color: Color(0xFF1691D5), fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _buildModalDataRow('(=) DEUDA TOTAL COMBINADA:', 'S/. ${deudaTotalCombinada.toStringAsFixed(2)}'),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Financial Inputs Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EVALUACIÓN DE LIQUIDEZ',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => _showEditMontoNoAfectoDialog(context),
                    icon: const Icon(Icons.edit, size: 14, color: Color(0xFF1691D5)),
                    label: Text(
                      'No Afecto: S/. ${_montoNoAfectoConfigured.toStringAsFixed(0)}',
                      style: const TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _ingresoController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Ingreso Total Mensual (S/)',
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  prefixIcon: const Icon(Icons.monetization_on_rounded, color: Color(0xFF1691D5), size: 18),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descuentoController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Retenciones / Descuentos Externos (S/)',
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  prefixIcon: const Icon(Icons.subtitles_off_rounded, color: Color(0xFF1691D5), size: 18),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _montoNoAfectoController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Ingreso No Afecto / Bonificaciones (S/ - Opcional)',
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  prefixIcon: const Icon(Icons.stars_rounded, color: Color(0xFF1691D5), size: 18),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _descuentoCbController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Descuento MultipleCB (S/)',
                        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                        prefixIcon: const Icon(Icons.account_balance_rounded, color: Color(0xFF1691D5), size: 18),
                      ),
                    ),
                  ),
                  if (cuotaTotalCombinada > 0) ...[
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFF1691D5).withValues(alpha: 0.1),
                          foregroundColor: const Color(0xFF1691D5),
                          side: const BorderSide(color: Color(0xFF1691D5), width: 1.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        icon: const Icon(Icons.touch_app_rounded, size: 14),
                        label: Text(
                          'Usar combinada\nS/. ${cuotaTotalCombinada.toStringAsFixed(2)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, height: 1.1),
                        ),
                        onPressed: () {
                          _descuentoCbController.text = cuotaTotalCombinada.toStringAsFixed(2);
                          setState(() {
                            _calculatedLiquidez = null;
                          });
                        },
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1691D5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.calculate_rounded, size: 20),
                  label: const Text('CALCULAR LIQUIDEZ Y EVALUAR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  onPressed: () {
                    final ingresoText = _ingresoController.text.trim();
                    final descuentoText = _descuentoController.text.trim();
                    final descuentoCbText = _descuentoCbController.text.trim();

                    if (ingresoText.isEmpty) {
                      CustomAlert.show(
                        context,
                        title: 'Ingresos Requeridos',
                        message: 'Por favor, ingresa el total de ingresos mensuales.',
                        type: AlertType.warning,
                        icon: Icons.monetization_on_rounded,
                      );
                      return;
                    }

                    final totalIngreso = double.tryParse(ingresoText) ?? 0.0;
                    final totalDescuento = double.tryParse(descuentoText) ?? 0.0;
                    final descuentoMultiplecb = double.tryParse(descuentoCbText) ?? 0.0;

                    final montoNoAfectoUser = double.tryParse(_montoNoAfectoController.text.trim());
                    final montoNoAfecto = montoNoAfectoUser ?? _montoNoAfectoConfigured;
                    final ingresoAjustado = (totalIngreso - montoNoAfecto).clamp(0.0, double.infinity);

                    final bMap = _getBoletaMap(totalIngresos: totalIngreso, totalDescuentos: totalDescuento, descuentoMultiplecb: descuentoMultiplecb);
                    double liquidez;
                    if (_evaluacionBoletaPrioridad && bMap != null) {
                      final res = BoletaPriorityEvaluator.evaluate(
                        bMap,
                        isPriorityMode: true,
                        restarDescuentosIgnorados: _restarDescuentosIgnorados,
                      );
                      liquidez = res.liquidezDisponible;
                    } else {
                      liquidez = (ingresoAjustado / 2) - (totalDescuento - descuentoMultiplecb);
                    }
                    final liquidezcr = (ingresoAjustado / 2) - totalDescuento;

                    setState(() {
                      _calculatedLiquidez = liquidez;

                      if (descuentoMultiplecb > 0) {
                        if (liquidez <= 0) {
                          _evaluationStatus = 'NO TIENE LIQUIDEZ';
                          _evaluationMessage = 'NO TIENE LIQUIDEZ PARA DESCUENTOS (Exceso de retenciones externas)';
                          _evaluationColor = Colors.redAccent;
                        } else if (liquidez < descuentoMultiplecb) {
                          _evaluationStatus = 'POSIBLE CRÉDITO (REDUCCIÓN DE CUOTA)';
                          _evaluationMessage = 'Posee descuento activo con MultipleCB (S/. ${descuentoMultiplecb.toStringAsFixed(2)}). Puede refinanciar reduciendo su cuota mensual a un máximo de S/. ${liquidez.toStringAsFixed(2)}.';
                          _evaluationColor = const Color(0xFFF59E0B);
                        } else {
                          _evaluationStatus = 'CRÉDITO O AMPLIACIÓN APROBADO';
                          _evaluationMessage = '¡Crédito o Ampliación Aprobada! Cuenta con margen para ampliar cuota de hasta +S/. ${liquidezcr.toStringAsFixed(2)}.';
                          _evaluationColor = const Color(0xFF10B981);
                        }
                      } else {
                        if (liquidez > 0) {
                          _evaluationStatus = 'APROBADO CON LIQUIDEZ';
                          _evaluationMessage = '¡El cliente cuenta con liquidez disponible para descuento directo!';
                          _evaluationColor = const Color(0xFF10B981);
                        } else {
                          _evaluationStatus = 'NO TIENE LIQUIDEZ';
                          _evaluationMessage = 'NO TIENE LIQUIDEZ PARA DESCUENTOS';
                          _evaluationColor = Colors.redAccent;
                        }
                      }
                    });

                    _showEvaluationResultModal(
                      context: context,
                      calculatedLiquidez: liquidez,
                      evaluationStatus: _evaluationStatus!,
                      evaluationMessage: _evaluationMessage!,
                      evaluationColor: _evaluationColor!,
                      deudaTotalCombinada: deudaTotalCombinada,
                      totalIngreso: totalIngreso,
                      montoNoAfecto: montoNoAfecto,
                      ingresoAjustado: ingresoAjustado,
                      totalDescuento: totalDescuento,
                      descuentoMultiplecb: descuentoMultiplecb,
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildProfileTab() {
    final authState = ref.watch(authProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Mi Perfil',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
        ),
        SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF1691D5).withOpacity(0.15),
                radius: 40,
                child: Icon(Icons.person, color: Color(0xFF1691D5), size: 40),
              ),
              SizedBox(height: 16),
              Text(
                authState.username ?? 'Asesor de Crédito',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
              ),
              SizedBox(height: 4),
              Text(
                'Asesor Autorizado CB',
                style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 13),
              ),
              SizedBox(height: 24),
              Divider(color: Theme.of(context).dividerColor),
              SizedBox(height: 8),
              _buildProfileRow(Icons.security_rounded, 'Rol de Acceso', authState.role ?? 'Asesor de Campo'),
              SizedBox(height: 12),
              _buildProfileRow(Icons.map_rounded, 'Región / Oficina', _userRegion),
              SizedBox(height: 12),
              _buildProfileRow(Icons.phone_android_rounded, 'Dispositivo', 'Soporte Offline Activo'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Configuraciones',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
        ),
        SizedBox(height: 16),
        _buildSettingsCardsList(),
      ],
    );
  }
}

