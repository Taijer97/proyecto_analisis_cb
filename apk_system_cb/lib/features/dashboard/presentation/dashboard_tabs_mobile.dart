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
        return _buildHistorialTab();
      case 3:
        return _buildSettingsTab();
      case 4:
        return _buildProfileTab();
      default:
        return _buildInicioTab();
    }
  }

  // Nav icon with optional alert badge
  Widget _buildNavIcon(IconData icon, bool active) {
    final alertas = (_creditData?['resumen_cuotas'] as Map<String, dynamic>? ?? {})['cuotas_no_cobradas_negro'] as int? ?? 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (alertas > 0 && !active)
          Positioned(
            top: -4,
            right: -6,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$alertas',
                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // --- TAB 1: INICIO (Owner and Credit List) ---
  Widget _buildInicioTab() {
    if (_searchResults == null || _searchResults!.isEmpty) {
      return const SizedBox.shrink();
    }

    final clientName = _clientInfo != null
        ? '${_clientInfo!['nombres'] ?? ''} ${_clientInfo!['apellidos'] ?? ''}'.trim()
        : 'Cliente Registrado';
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
                color: const Color(0xFF1A2235),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.04)),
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
                        child: const Icon(Icons.person_pin_rounded, color: Color(0xFF1691D5), size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clientName,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.badge_outlined, size: 12, color: Color(0xFF64748B)),
                                const SizedBox(width: 4),
                                Text(
                                  'DNI: $clientDni',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                ),
                                const SizedBox(width: 12),
                                const Icon(Icons.folder_shared_outlined, size: 12, color: Color(0xFF64748B)),
                                const SizedBox(width: 4),
                                Text(
                                  'Mod: $codigoModular',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10, height: 20),
                  Row(
                    children: [
                      const Text(
                        'Estado Lab: ',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold),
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
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Icon(Icons.school_outlined, size: 12, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'IIEE: ${_ugelData!['iiee'] ?? 'N/A'}',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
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
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Ingreso Bruto:', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                              const SizedBox(height: 2),
                              Text(
                                'S/. ${bruto.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Desc. Planilla (Calc):', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                              const SizedBox(height: 2),
                              Text(
                                'S/. ${descuentoCalculado.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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
        
        const SizedBox(height: 20),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'CRÉDITOS VIGENTES:',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1691D5).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Total: ${_searchResults!.length}',
                style: const TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),

        // List of found credits
        ..._searchResults!.map((c) {
          final Map<String, dynamic> cMap = c is Map<String, dynamic> ? c : Map<String, dynamic>.from(c as Map);
          final double total = _toDouble(cMap['monto_total'] ?? cMap['credito']?['monto_total']);
          final double debt = _toDouble(cMap['deuda_total'] ?? cMap['credito']?['deuda_total']);
          final String status = cMap['estado']?.toString() ?? cMap['credito']?['estado']?.toString() ?? 'PENDIENTE';
          final String convenio = cMap['convenio']?.toString() ?? cMap['credito']?['convenio']?.toString() ?? 'CP';
          
          final List cuotas = cMap['historial_cuotas'] ?? [];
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
              color: const Color(0xFF1A2235),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? const Color(0xFF1691D5) : Colors.white.withOpacity(0.04),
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
                                  color: isSelected ? const Color(0xFF1691D5) : const Color(0xFF64748B), 
                                  size: 18
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Crédito ID: ${c['id'] == 0 ? "NUEVO CLIENTE" : c['id']}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14),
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
                                      child: const Padding(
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
                                const SizedBox(width: 8),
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
                        const Divider(color: Colors.white12, height: 20),
                        
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Monto Total:', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'S/. ${total.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Deuda Pendiente:', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'S/. ${debt.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Cuota Mensual:', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'S/. ${cuotaMensual.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Convenio:', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                                  const SizedBox(height: 2),
                                  Text(
                                    convenio,
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF1691D5).withOpacity(0.08) : Colors.white.withOpacity(0.02),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isSelected ? Icons.check_circle_outline_rounded : Icons.arrow_forward_rounded,
                                color: isSelected ? const Color(0xFF1691D5) : const Color(0xFF64748B),
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isSelected ? 'CRÉDITO ACTIVO (TOCA PARA VER)' : 'TOCA PARA SELECCIONAR Y VER DETALLES',
                                style: TextStyle(
                                  color: isSelected ? const Color(0xFF1691D5) : const Color(0xFF64748B),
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

  // --- TAB 2: VER (Resumen de Crédito matching screen 1) ---
  Widget _buildVerTab() {
    if (_creditData == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.visibility_off_outlined, size: 48, color: Color(0xFF64748B)),
              SizedBox(height: 12),
              Text(
                'Selecciona un crédito en la pestaña Inicio\npara ver su resumen.',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final double total = _toDouble(_creditData!['monto_total'] ?? _creditData!['credito']?['monto_total']);
    final double debt = _toDouble(_creditData!['deuda_total'] ?? _creditData!['credito']?['deuda_total']);
    final double paid = (total - debt).clamp(0.0, total > 0 ? total : double.infinity);
    final resumen = _creditData!['resumen_cuotas'] as Map<String, dynamic>? ?? {};
    final int pagadas = _toInt(resumen['cuotas_pagadas_azul']);
    final int alertas = _toInt(resumen['cuotas_no_cobradas_negro']);
    final int faltantes = _toInt(resumen['cuotas_faltantes_verde']);
    final int totales = _toInt(_creditData!['numero_cuotas'] ?? _creditData!['credito']?['numero_cuotas'], _toInt(resumen['total_cuotas'], 12));

    final double progressMoney = total <= 0 ? 0.0 : (paid / total).clamp(0.0, 1.0);
    final double progressCuotas = totales <= 0 ? 0.0 : (pagadas / totales).clamp(0.0, 1.0);


    final List cuotas = _creditData!['historial_cuotas'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Resumen de Crédito Card
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2235),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: const Color(0xFF1691D5).withOpacity(0.05), blurRadius: 10, spreadRadius: 1),
            ],
          ),
          child: Column(
            children: [
              const Text('Resumen de Crédito', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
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
                                    progressColor: const Color(0xFF1691D5),
                                    backgroundColor: Colors.white.withOpacity(0.04),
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
                                    progressColor: const Color(0xFF1691D5),
                                    backgroundColor: Colors.white.withOpacity(0.04),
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
                  Text('$pagadas Cobradas', style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                  const SizedBox(width: 10),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent),
                  ),
                  const SizedBox(width: 4),
                  Text('$alertas Alertas', style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                  const SizedBox(width: 10),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF334155)),
                  ),
                  const SizedBox(width: 4),
                  Text('$faltantes Pendientes', style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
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

        // Calendar Row of Cuotas at bottom
        const Text('Calendario de Cuotas', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold)),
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
                      color: blockColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: blockColor.withOpacity(0.4)),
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
        const SizedBox(height: 24),
        // Botón escanear boleta
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BoletaUploadScreen()),
          ).then((_) {
            // Al regresar, si hay boleta escaneada, abrir el modal
            final boleta = ref.read(boletaScaneadaProvider);
            if (boleta != null && mounted) {
              _showAnalysisModal(context);
            }
          }),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF1691D5),
            side: const BorderSide(color: Color(0xFF1691D5), width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.document_scanner_rounded, size: 18),
          label: const Text(
            'SUBIR BOLETA PDF',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: () => _showAnalysisModal(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1691D5),
            foregroundColor: const Color(0xFF202632),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
          ),
          icon: const Icon(Icons.analytics_rounded, size: 20),
          label: const Text(
            'ANÁLISIS DE CRÉDITO',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
          ),
        ),
      ],
    );
  }


  // --- TAB 3: HISTORIAL (Pagos e Historial matching screen 3) ---
  Widget _buildHistorialTab() {
    if (_creditData == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history_toggle_off_rounded, size: 48, color: Color(0xFF64748B)),
              SizedBox(height: 12),
              Text(
                'Selecciona un crédito en la pestaña Inicio\npara ver su historial.',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final List cuotas = _creditData!['historial_cuotas'] ?? [];

    // Group cuotas by year
    final Map<int, List<dynamic>> cuotasByYear = {};
    for (var c in cuotas) {
      final int year = c['anio'] ?? DateTime.now().year;
      cuotasByYear.putIfAbsent(year, () => []).add(c);
    }
    
    // Sort years ascending (oldest first, newer below)
    final sortedYears = cuotasByYear.keys.toList()..sort((a, b) => a.compareTo(b));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Pagos e Historial', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        // Almanac Layout (Grouped by Year)
        ...sortedYears.map((year) {
          final yearCuotas = cuotasByYear[year]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  '$year:',
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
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
                          color: blockColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: blockColor.withOpacity(0.4), width: 1.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              monthAbbr,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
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

        // Movements/Payments List (Including Paid & Missed/Alert uncollected payments)
        const Text('Movimientos Recientes', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),

        Builder(
          builder: (context) {
            // Include paid (AZUL) and missed (NEGRO / NO_COBRADA) cuotas
            final List movements = cuotas.where((c) => c['color'] == 'AZUL' || c['color'] == 'NEGRO' || c['estado'] == 'NO_COBRADA').toList();
            
            if (movements.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: Center(
                  child: Text('No hay movimientos registrados en esta cuenta.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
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
                final double value = _toDouble(item['monto']);
                final String dateRaw = item['fecha_vencimiento'] ?? '';
                final String date = dateRaw.length >= 10 ? dateRaw.substring(0, 10) : dateRaw;
                final String color = item['color'];
                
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
                      color: const Color(0xFF1A2235),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: stateColor.withOpacity(0.12)),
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
                                      color: stateColor.withOpacity(0.12),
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
                                          color: isMissed ? Colors.redAccent : Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          decoration: isMissed ? TextDecoration.lineThrough : null,
                                        ),
                                      ),
                                      Text(
                                        isMissed ? 'Venció: $date' : 'Procesado: $date',
                                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: stateColor.withOpacity(0.1),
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
      ],
    );
  }

  Widget _buildProfileTab() {
    final authState = ref.watch(authProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Mi Perfil',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2235),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.02)),
          ),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF1691D5).withOpacity(0.15),
                radius: 40,
                child: const Icon(Icons.person, color: Color(0xFF1691D5), size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                authState.username ?? 'Asesor de Crédito',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              const Text(
                'Asesor Autorizado CB',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
              const SizedBox(height: 24),
              const Divider(color: Colors.white12),
              const SizedBox(height: 8),
              _buildProfileRow(Icons.security_rounded, 'Rol de Acceso', authState.role ?? 'Asesor de Campo'),
              const SizedBox(height: 12),
              _buildProfileRow(Icons.map_rounded, 'Región / Oficina', _userRegion),
              const SizedBox(height: 12),
              _buildProfileRow(Icons.phone_android_rounded, 'Dispositivo', 'Soporte Offline Activo'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const SedesDownloadScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1691D5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.cloud_download_rounded),
          label: const Text('Descarga Offline por Sede', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildSettingsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Configuraciones',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        _buildSettingsCardsList(),
      ],
    );
  }
}

