// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// Shared widget components used across mobile and tablet layouts
/// for _DashboardScreenState.
extension DashboardSharedWidgets on _DashboardScreenState {

  Widget _buildSearchingShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Status message with animated dots
        Center(
          child: Column(
            children: [
              SizedBox(
                width: 40, height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    const Color(0xFF1691D5).withOpacity(0.7),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Consultando bases de datos...',
                style: TextStyle(color: Color(0xFF1691D5), fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                'Esto puede tardar unos segundos',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Skeleton: Client profile card
        ShimmerBlock(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2235),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 160, height: 14,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 100, height: 10,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 60, height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Skeleton: Stats row (3 small cards)
        ShimmerBlock(
          child: Row(
            children: List.generate(3, (i) => Expanded(
              child: Container(
                margin: EdgeInsets.only(left: i > 0 ? 8 : 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2235),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40, height: 8,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 55, height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ),
        ),
        const SizedBox(height: 12),

        // Skeleton: Large data card
        ShimmerBlock(
          child: Container(
            padding: const EdgeInsets.all(16),
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF1A2235),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120, height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity, height: 10,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 200, height: 10,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOwnerCardContent() {
    final clientName = _clientInfo != null
        ? '${_clientInfo!['nombres'] ?? ''} ${_clientInfo!['apellidos'] ?? ''}'.trim()
        : 'Cliente Registrado';
    final clientDni = _clientInfo?['dni'] ?? _dniSearchController.text.trim();
    final firstCredit = _searchResults!.first;
    final String codigoModular = firstCredit['codigo_modular'] ?? firstCredit['numero_contrato'] ?? 'N/A';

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
      estadoLaboral = 'Nombrado';
      estadoColor = Colors.teal;
    } else if (tipser.isEmpty && ceseStr.isEmpty) {
      estadoLaboral = 'Sin Especificar';
      estadoColor = Colors.orangeAccent;
    } else {
      estadoLaboral = 'Nombrado';
      estadoColor = Colors.teal;
    }

    final double bruto = _ugelData != null ? _toDouble(_ugelData!['bruto']) : 0.0;
    final double liquido = _ugelData != null ? _toDouble(_ugelData!['liquido']) : 0.0;
    final double descuentoCalculado = (bruto - liquido).clamp(0.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(20),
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
          const Divider(color: Colors.white10, height: 24),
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
            const SizedBox(height: 16),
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
  }

  Widget _buildCreditCardItem(dynamic c) {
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
                title: 'Crédito Seleccionado',
                message: 'Mostrando detalles del contrato S/. ${total.toStringAsFixed(2)}',
                type: AlertType.success,
                icon: Icons.check_circle_outline_rounded,
                duration: const Duration(seconds: 2),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Convenio: $convenio',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: badgeColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: TextStyle(color: badgeColor, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Préstamo', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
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
                                  const Text('Saldo Deuda', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'S/. ${debt.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            if (cuotaMensual > 0)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Cuota Estim.', style: TextStyle(color: Color(0xFF64748B), fontSize: 10)),
                                    const SizedBox(height: 2),
                                    Text(
                                      'S/. ${cuotaMensual.toStringAsFixed(2)}',
                                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF64748B)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPendingLoansSection() {
    if (!_isOnline) {
      return Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.withOpacity(0.2)),
        ),
        child: const Row(
          children: [
            Icon(Icons.wifi_off_rounded, color: Colors.amberAccent, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Sin conexión: No se pudieron consultar préstamos pendientes en Cooperativa CB.',
                style: TextStyle(color: Colors.amberAccent, fontSize: 11),
              ),
            ),
          ],
        ),
      );
    }

    if (_isLoadingPendingLoans) {
      return Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2235),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1691D5)),
              ),
              SizedBox(width: 12),
              Text(
                'Consultando préstamos pendientes en Cooperativa CB...',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    if (_pendingLoans == null) {
      return const SizedBox.shrink();
    }

    if (_pendingLoans!.isEmpty) {
      return Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2235),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: Colors.greenAccent, size: 20),
            SizedBox(width: 10),
            Text(
              'Sin préstamos pendientes en Cooperativa CB.',
              style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'PRÉSTAMOS PENDIENTES (COOPERATIVA CB):',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'En curso: ${_pendingLoans!.length}',
                style: const TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._pendingLoans!.map((loan) {
          final Map<String, dynamic> lMap = loan is Map<String, dynamic> ? loan : Map<String, dynamic>.from(loan as Map);
          final String code = lMap['loanCode'] ?? 'N/A';
          final String granted = lMap['grantedAmount'] ?? 'S/. 0.00';
          final String installment = lMap['monthlyInstallment'] ?? 'S/. 0.00';
          final String remaining = lMap['remainingBalance'] ?? 'S/. 0.00';
          final String responsible = lMap['responsible'] ?? 'No especificado';
          final String dateStr = lMap['approvalDate'] ?? '';
          
          String formattedDate = 'N/A';
          if (dateStr.isNotEmpty) {
            try {
              final parsed = DateTime.parse(dateStr);
              formattedDate = "${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}";
            } catch (_) {}
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2235),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.redAccent.withOpacity(0.15), width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Préstamo Código: $code',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'En curso',
                        style: TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white10, height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLoanItemDetail('Monto Otorgado', granted),
                    _buildLoanItemDetail('Cuota Mensual', installment),
                    _buildLoanItemDetail('Saldo Pendiente', remaining),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Aprobación: $formattedDate',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                    ),
                    Flexible(
                      child: Text(
                        'Resp: $responsible',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLoanItemDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 9)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSettingsCardsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Biometric Security Card
        if (_hasBiometricHardware) ...[
          const Text(
            'Seguridad Biométrica',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2235),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _isBiometricEnabled ? const Color(0xFF10B981).withValues(alpha: 0.4) : Colors.white10),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _isBiometricEnabled ? const Color(0xFF10B981).withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _biometricIcon,
                    color: _isBiometricEnabled ? const Color(0xFF10B981) : Colors.white60,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Acceso por $_biometricLabel',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Iniciar sesión con $_biometricLabel sin ingresar contraseña',
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isBiometricEnabled,
                  activeTrackColor: const Color(0xFF10B981).withValues(alpha: 0.5),
                  activeColor: const Color(0xFF10B981),
                  onChanged: (value) async {
                    if (value) {
                      _showEnrollBiometricModal(context);
                    } else {
                      final biometricService = ref.read(biometricServiceProvider);
                      await biometricService.setBiometricEnabled(false);
                      setState(() => _isBiometricEnabled = false);
                      if (mounted) {
                        CustomAlert.show(
                          context,
                          title: '$_biometricLabel Desactivada',
                          message: 'El inicio de sesión por $_biometricLabel ha sido desactivado.',
                          type: AlertType.info,
                          icon: _biometricIcon,
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // 2. Search Preference Card
        const Text(
          'Preferencia de Búsqueda',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2235),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _preferLocalSearch ? const Color(0xFF1691D5).withValues(alpha: 0.4) : Colors.white10),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _preferLocalSearch ? const Color(0xFF1691D5).withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.find_in_page_rounded,
                  color: _preferLocalSearch ? const Color(0xFF1691D5) : Colors.white60,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Búsqueda Local Primero',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _preferLocalSearch
                        ? 'Revisa datos locales descargados antes de consultar al servidor en línea.'
                        : 'Ignora caché local en línea y consulta directamente al servidor.',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _preferLocalSearch,
                activeTrackColor: const Color(0xFF1691D5).withValues(alpha: 0.5),
                activeColor: const Color(0xFF1691D5),
                onChanged: (value) async {
                  final storage = ref.read(secureStorageProvider);
                  await storage.write(key: 'prefer_local_search', value: value.toString());
                  setState(() {
                    _preferLocalSearch = value;
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 3. Credit Evaluation Setting Card
        const Text(
          'Configuración de Evaluación',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2235),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.money_off_rounded,
                  color: Color(0xFF1691D5),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monto Ingreso No Afecto',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Configurado: S/. ${_montoNoAfectoConfigured.toStringAsFixed(2)}',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1691D5).withValues(alpha: 0.2),
                  foregroundColor: const Color(0xFF1691D5),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: Color(0xFF1691D5), width: 1),
                  ),
                ),
                icon: const Icon(Icons.edit_rounded, size: 14),
                label: const Text('EDITAR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                onPressed: () => _showEditMontoNoAfectoDialog(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2235),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.02)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1691D5), size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildModalDataRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

