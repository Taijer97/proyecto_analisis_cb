// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// Tablet tab builder methods for _DashboardScreenState.
extension DashboardTabsTablet on _DashboardScreenState {
  // --- Tablet Layout Helper Widget Methods ---

  Widget _buildTabletSidebar(BuildContext context, dynamic authState) {
    return Container(
      width: 120,
      decoration: const BoxDecoration(
        color: Color(0xFF2C3545),
        border: Border(
          right: BorderSide(color: Colors.white10, width: 1),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Image.asset(
            'assets/logo-cb.png',
            height: 40,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Text(
                'COOPERATIVA\nCB',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1691D5), fontSize: 13),
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isOnline ? Colors.teal.withOpacity(0.12) : Colors.redAccent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isOnline ? Colors.teal.withOpacity(0.4) : Colors.redAccent.withOpacity(0.4),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _isOnline ? Colors.teal : Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _isOnline ? 'ONLINE' : 'OFFLINE',
                  style: TextStyle(
                    color: _isOnline ? Colors.teal : Colors.redAccent,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 16),
          
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSidebarItem(0, Icons.home_rounded, 'Inicio'),
                _buildSidebarItem(1, Icons.visibility_rounded, 'Ver'),
                _buildSidebarItem(2, Icons.history_rounded, 'Historial', hasAlerts: true),
                _buildSidebarItem(3, Icons.settings_rounded, 'Ajustes'),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text('Salir', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
            onTap: () async {
              final confirmed = await CustomConfirmDialog.show(
                context,
                title: 'Cerrar Sesión',
                message: '¿Deseas cerrar la sesión activa del asesor?',
                confirmLabel: 'Cerrar Sesión',
                cancelLabel: 'Cancelar',
                icon: Icons.logout_rounded,
                iconColor: Colors.redAccent,
                confirmColor: Colors.redAccent,
              );
              if (confirmed == true) {
                await ref.read(authProvider.notifier).logout();
                if (mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int tabIndex, IconData icon, String label, {bool hasAlerts = false}) {
    final bool isSelected = _currentTab == tabIndex;
    final alertCount = (_creditData?['resumen_cuotas'] as Map<String, dynamic>? ?? {})['cuotas_no_cobradas_negro'] as int? ?? 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _currentTab = tabIndex;
            _tabKey++;
          });
          if (tabIndex == 3) {
            _loadCacheCounts();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isSelected ? const Color(0xFF1691D5) : Colors.transparent,
                width: 4,
              ),
            ),
            color: isSelected ? Colors.white.withOpacity(0.04) : Colors.transparent,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    color: isSelected ? const Color(0xFF1691D5) : const Color(0xFF64748B),
                    size: 24,
                  ),
                  if (hasAlerts && alertCount > 0 && !isSelected)
                    Positioned(
                      top: -4,
                      right: -6,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$alertCount',
                            style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabletSearchBox(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2235),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _dniSearchController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Buscar por DNI del cliente...',
                hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Color(0xFF1691D5), size: 20),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1691D5),
              foregroundColor: const Color(0xFF202632),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isSearching ? null : _queryDniOnline,
            icon: _isSearching
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF202632)),
                  )
                : const Icon(Icons.search_rounded, size: 18),
            label: const Text('BUSCAR DNI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletWelcomeScreen() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60.0),
      child: Column(
        children: [
          ScaleTransition(
            scale: _pulseAnim ?? const AlwaysStoppedAnimation(1.0),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1691D5).withOpacity(0.08),
                border: Border.all(color: const Color(0xFF1691D5).withOpacity(0.2), width: 1.5),
              ),
              child: const Icon(Icons.person_search_rounded, size: 48, color: Color(0xFF1691D5)),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Ingresa el número de documento del cliente\npara cargar su historial de créditos.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDownloadBanner(BuildContext context) {
    final activeTask = ref.read(sedeDownloadProvider.notifier).activeTask;
    ref.watch(sedeDownloadProvider);
    if (activeTask != null && activeTask.isDownloading) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1691D5).withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1691D5).withOpacity(0.4)),
        ),
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const SedesDownloadScreen()),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1691D5)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Descargando ${activeTask.sedeNombre}: ${activeTask.procesados} / ${activeTask.total} créditos (${(activeTask.progress * 100).toInt()}%)',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF1691D5), size: 20),
              ],
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildActiveTabContentTablet() {
    switch (_currentTab) {
      case 0:
        return _buildInicioTabTablet();
      case 1:
        return _buildVerTabTablet();
      case 2:
        return _buildHistorialTabTablet();
      case 3:
        return _buildSettingsTabTablet();
      case 4:
        return _buildProfileTabTablet();
      default:
        return _buildInicioTabTablet();
    }
  }

  Widget _buildInicioTabTablet() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Client Details and Ugel Plaza info
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildOwnerCardContent(),
              _buildPendingLoansSection(),
            ],
          ),
        ),
        const SizedBox(width: 24),
        // Right Column: Active Credits list
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'CRÉDITOS VIGENTES:',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
              const SizedBox(height: 16),
              ..._searchResults!.map((c) => _buildCreditCardItem(c)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerTabTablet() {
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2235),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF1691D5).withOpacity(0.05), blurRadius: 10, spreadRadius: 1),
                  ],
                ),
                child: Column(
                  children: [
                    const Text('Resumen de Crédito', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: progressMoney),
                                duration: const Duration(milliseconds: 800),
                                builder: (_, value, __) {
                                  return CustomPaint(
                                    size: const Size(100, 100),
                                    painter: ArcProgressPainter(
                                      progress: value,
                                      progressColor: const Color(0xFF1691D5),
                                      backgroundColor: Colors.white.withOpacity(0.04),
                                      strokeWidth: 6.0,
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
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: progressCuotas),
                                duration: const Duration(milliseconds: 800),
                                builder: (_, value, __) {
                                  return CustomPaint(
                                    size: const Size(100, 100),
                                    painter: ArcProgressPainter(
                                      progress: value,
                                      progressColor: const Color(0xFF1691D5),
                                      backgroundColor: Colors.white.withOpacity(0.04),
                                      strokeWidth: 6.0,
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
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF10B981))),
                        const SizedBox(width: 4),
                        Text('$pagadas Cobradas', style: const TextStyle(color: Color(0xFF64748B), fontSize: 9)),
                        const SizedBox(width: 8),
                        Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent)),
                        const SizedBox(width: 4),
                        Text('$alertas Alertas', style: const TextStyle(color: Color(0xFF64748B), fontSize: 9)),
                        const SizedBox(width: 8),
                        Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF334155))),
                        const SizedBox(width: 4),
                        Text('$faltantes Pendientes', style: const TextStyle(color: Color(0xFF64748B), fontSize: 9)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildBadgeCard('Estado', _creditData!['estado'] ?? 'Activo', Colors.greenAccent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildBadgeCard('Avance', '$pagadas/$totales', const Color(0xFF1691D5)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BoletaUploadScreen()),
                ).then((_) {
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                ),
                icon: const Icon(Icons.analytics_rounded, size: 20),
                label: const Text(
                  'ANÁLISIS DE CRÉDITO',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                ),
              ),

            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Calendario de Cuotas (Detalle)', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: cuotas.map((item) {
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
                    blockColor = const Color(0xFF334155);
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
                        width: 68,
                        height: 56,
                        decoration: BoxDecoration(
                          color: blockColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: blockColor.withOpacity(0.4)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon, color: blockColor, size: 14),
                            const SizedBox(height: 4),
                            Text(
                              'N°$cuotaNum',
                              style: TextStyle(color: blockColor, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistorialTabTablet() {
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

    final Map<int, List<dynamic>> cuotasByYear = {};
    for (var c in cuotas) {
      final int year = c['anio'] ?? DateTime.now().year;
      cuotasByYear.putIfAbsent(year, () => []).add(c);
    }
    
    final sortedYears = cuotasByYear.keys.toList()..sort((a, b) => a.compareTo(b));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Pagos e Historial (Almanaque)', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...sortedYears.map((year) {
                final yearCuotas = cuotasByYear[year]!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Text(
                        '$year:',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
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
                              width: 60,
                              height: 44,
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
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                                  ),
                                  if (icon != null) ...[
                                    const SizedBox(height: 2),
                                    Icon(icon, color: blockColor, size: 10),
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
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Movimientos Recientes', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final List movements = cuotas.where((c) => c['color'] == 'AZUL' || c['color'] == 'NEGRO' || c['estado'] == 'NO_COBRADA').toList();
                  
                  if (movements.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text('No hay movimientos registrados en esta cuenta.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      ),
                    );
                  }

                  return Column(
                    children: movements.map((item) {
                      final int year = item['anio'] ?? DateTime.now().year;
                      final int monthNum = item['mes'] ?? 1;
                      final String monthAbbr = _getMonthAbbr(monthNum);
                      final String color = item['color'];
                      final double amount = _toDouble(item['monto']);
                      final String dateStr = item['fecha_vencimiento']?.toString() ?? 'S/D';

                      final bool isMissed = color == 'NEGRO' || item['estado'] == 'NO_COBRADA';
                      final String opTitle = isMissed ? 'Cuota No Cobrada' : 'Cobro por Planilla';
                      final String opSubtitle = 'Vence: $dateStr';
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF202632).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.03)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: (isMissed ? Colors.redAccent : const Color(0xFF10B981)).withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isMissed ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                                color: isMissed ? Colors.redAccent : const Color(0xFF10B981),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opTitle,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    opSubtitle,
                                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'S/. ${amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: isMissed ? Colors.redAccent : const Color(0xFF10B981),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$monthAbbr-$year',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 9),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTabTablet() {
    final authState = ref.watch(authProvider);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Container(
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
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const SedesDownloadScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1691D5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.cloud_download_rounded),
                label: const Text('Descarga Offline por Sede', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTabTablet() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Configuraciones de la Aplicación',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        _buildSettingsCardsList(),
      ],
    );
  }
}

