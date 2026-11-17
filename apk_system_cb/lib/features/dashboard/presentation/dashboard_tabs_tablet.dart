// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// Tablet tab builder methods for _DashboardScreenState.
extension DashboardTabsTablet on _DashboardScreenState {
  // --- Tablet Layout Helper Widget Methods ---

  Widget _buildTabletSidebar(BuildContext context, dynamic authState) {
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          right: BorderSide(color: Theme.of(context).dividerColor, width: 1),
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: 24),
          Image.asset(
            'assets/logo-cb.png',
            height: 40,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Text(
                'COOPERATIVA\nCB',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1691D5), fontSize: 13),
              );
            },
          ),
          SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _isOnline ? Colors.teal.withValues(alpha: 0.12) : Colors.redAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isOnline ? Colors.teal.withValues(alpha: 0.4) : Colors.redAccent.withValues(alpha: 0.4),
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
                SizedBox(width: 6),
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
          SizedBox(height: 24),
          Divider(color: Theme.of(context).dividerColor, height: 1),
          SizedBox(height: 16),
          
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSidebarItem(0, Icons.home_rounded, 'Inicio'),
                _buildSidebarItem(1, Icons.visibility_rounded, 'Ver'),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: Tooltip(
                    message: 'Escanear QR Boleta Minedu',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _openQrScanner,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1691D5), Color(0xFF0D6EFD)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1691D5).withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 24),
                              SizedBox(height: 4),
                              Text(
                                'Escanear QR',
                                style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildSidebarItem(2, Icons.analytics_rounded, 'Análisis'),
                _buildSidebarItem(3, Icons.settings_rounded, 'Ajustes'),
              ],
            ),
          ),
          Divider(color: Theme.of(context).dividerColor, height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: Text('Salir', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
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
          SizedBox(height: 12),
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
            color: isSelected ? Theme.of(context).dividerColor : Colors.transparent,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    color: isSelected ? Color(0xFF1691D5) : (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)),
                    size: 24,
                  ),
                  if (hasAlerts && alertCount > 0 && !isSelected)
                    Positioned(
                      top: -4,
                      right: -6,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$alertCount',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 8, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)),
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
    final bool hasData = _searchResults != null || _creditData != null || _dniSearchController.text.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _dniSearchController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Buscar por DNI del cliente...',
                hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Color(0xFF1691D5), size: 20),
                suffixIcon: hasData
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20, color: Colors.grey),
                        tooltip: 'Limpiar datos y comenzar de cero',
                        onPressed: _resetSearchAndState,
                      )
                    : null,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(width: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1691D5),
              foregroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isSearching ? null : _queryDniOnline,
            icon: _isSearching
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.surfaceContainerHigh),
                  )
                : Icon(Icons.search_rounded, size: 18),
            label: Text('BUSCAR DNI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
          ),
          if (hasData) ...[
            SizedBox(width: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.5), width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _resetSearchAndState,
              icon: Icon(Icons.cleaning_services_rounded, size: 18),
              label: Text('NUEVA CONSULTA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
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
                color: const Color(0xFF1691D5).withValues(alpha: 0.08),
                border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.2), width: 1.5),
              ),
              child: Icon(Icons.person_search_rounded, size: 48, color: Color(0xFF1691D5)),
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Ingresa el número de documento del cliente\npara cargar su historial de créditos.',
            style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 14),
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
          color: const Color(0xFF1691D5).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.4)),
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
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1691D5)),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Descargando ${activeTask.sedeNombre}: ${activeTask.procesados} / ${activeTask.total} créditos (${(activeTask.progress * 100).toInt()}%)',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Color(0xFF1691D5), size: 20),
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
        return _buildAnalysisTabTablet();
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
        SizedBox(width: 24),
        // Right Column: Active Credits list
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CRÉDITOS VIGENTES:',
                    style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1691D5).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Total: ${_searchResults!.length}',
                      style: TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              ..._searchResults!.map((c) => _buildCreditCardItem(c)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerTabTablet() {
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

    final Map<int, List<dynamic>> cuotasByYear = {};
    for (var c in cuotas) {
      final int year = c['anio'] ?? DateTime.now().year;
      cuotasByYear.putIfAbsent(year, () => []).add(c);
    }
    final sortedYears = cuotasByYear.keys.toList()..sort((a, b) => a.compareTo(b));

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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Resumen, Badges, Combined Card & Navigation
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF1691D5).withValues(alpha: 0.05), blurRadius: 10, spreadRadius: 1),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text('Resumen de Crédito', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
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
                                        backgroundColor: Theme.of(context).dividerColor,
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
                                        backgroundColor: Theme.of(context).dividerColor,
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
                          Text('$pagadas Cobradas', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 9)),
                          const SizedBox(width: 8),
                          Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent)),
                          const SizedBox(width: 4),
                          Text('$alertas Alertas', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 9)),
                          const SizedBox(width: 8),
                          Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF334155))),
                          const SizedBox(width: 4),
                          Text('$faltantes Pendientes', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? const Color(0xFF64748B)), fontSize: 9)),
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

                // Combined Credit Summary Card (Simplified)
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
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '+$cantidadPendientes pend.',
                                style: const TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
                            const Text('(+) Cuota Préstamos Pend.:', style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                            Text('S/. ${totalCuotaPendientes.toStringAsFixed(2)}', style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Divider(color: Theme.of(context).dividerColor, height: 1),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('(=) CUOTA TOTAL COMBINADA:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 11, fontWeight: FontWeight.bold)),
                            Text(
                              'S/. ${cuotaTotalCombinada.toStringAsFixed(2)}',
                              style: const TextStyle(color: Color(0xFF1691D5), fontSize: 12, fontWeight: FontWeight.w800),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                  icon: const Icon(Icons.analytics_rounded, size: 20),
                  label: const Text(
                    'IR A ANÁLISIS DE CRÉDITO',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 24),

        // Right Column: Calendario de Cuotas & Pagos e Historial
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Calendario de Cuotas (Detalle)', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.bold)),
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
                            color: blockColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: blockColor.withValues(alpha: 0.4)),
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

                const SizedBox(height: 24),
                Text('Pagos e Historial (Almanaque)', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                ...sortedYears.map((year) {
                  final yearCuotas = cuotasByYear[year]!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Text(
                          '$year:',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.bold),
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
                              borderRadius: BorderRadius.circular(8),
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
                                width: 70,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: blockColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: blockColor.withValues(alpha: 0.4), width: 1.2),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      monthAbbr,
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 11),
                                    ),
                                    if (icon != null) ...[
                                      const SizedBox(height: 2),
                                      Icon(icon, color: blockColor, size: 11),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                }).toList(),

                const SizedBox(height: 20),

                // Movements / Payments List
                Text('Movimientos Recientes', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.bold)),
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

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: stateColor.withValues(alpha: 0.12)),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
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
                        );
                      },
                    );
                  }
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- TAB 3: ANÁLISIS DE CRÉDITO TABLET ---
  Widget _buildAnalysisTabTablet() {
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Streamlined Combined Summary & Inputs Form
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Análisis de Crédito & Liquidez',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                ),
                const SizedBox(height: 16),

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
              ],
            ),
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
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF1691D5).withValues(alpha: 0.15),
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
        ),
      ],
    );
  }

  Widget _buildSettingsTabTablet() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Configuraciones de la Aplicación',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
        ),
        SizedBox(height: 16),
        _buildSettingsCardsList(),
      ],
    );
  }
}

