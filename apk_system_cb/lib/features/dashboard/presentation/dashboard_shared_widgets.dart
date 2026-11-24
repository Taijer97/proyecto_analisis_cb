// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// Shared widget components used across mobile and tablet layouts
/// for _DashboardScreenState.
extension DashboardSharedWidgets on _DashboardScreenState {

  Widget _buildSearchingShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Animated step-by-step progress indicator
        _SearchingProgressIndicator(),
        SizedBox(height: 24),

        // Skeleton: Client profile card
        ShimmerBlock(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 160, height: 14,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        width: 100, height: 10,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 60, height: 24,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12),

        // Skeleton: Stats row (3 small cards)
        ShimmerBlock(
          child: Row(
            children: List.generate(3, (i) => Expanded(
              child: Container(
                margin: EdgeInsets.only(left: i > 0 ? 8 : 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40, height: 8,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: 55, height: 16,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ),
        ),
        SizedBox(height: 12),

        // Skeleton: Credit detail card
        ShimmerBlock(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120, height: 12,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  width: double.infinity, height: 10,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 10),
                Container(
                  width: 200, height: 10,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 10),
                Container(
                  width: 140, height: 10,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12),

        // Skeleton: Loan/Payment progress card
        ShimmerBlock(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 90, height: 10,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        width: 60, height: 10,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(3),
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

  Widget _buildOwnerCardContent() {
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
          Divider(color: Theme.of(context).dividerColor, height: 24),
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
            SizedBox(height: 16),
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
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
                            ),
                            SizedBox(width: 8),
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
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Préstamo', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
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
                                  Text('Saldo Deuda', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                                  SizedBox(height: 2),
                                  Text(
                                    'S/. ${debt.toStringAsFixed(2)}',
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            if (cuotaMensual > 0)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Cuota Estim.', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
                                    SizedBox(height: 2),
                                    Text(
                                      'S/. ${cuotaMensual.toStringAsFixed(2)}',
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 14, color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B))),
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
          color: Colors.amber.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
        ),
        child: Row(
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
      // Rich skeleton shimmer for pending loans
      return ShimmerBlock(
        child: Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row skeleton
              Row(
                children: [
                  Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1691D5).withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    width: 180, height: 11,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 40, height: 9,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14),
              // Fake loan row 1
              _buildLoanSkeletonRow(),
              SizedBox(height: 10),
              // Divider skeleton
              Container(
                height: 1,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              SizedBox(height: 10),
              // Fake loan row 2 (shorter)
              _buildLoanSkeletonRow(short: true),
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
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: Colors.greenAccent, size: 20),
            SizedBox(width: 10),
            Text(
              'Sin préstamos pendientes.',
              style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PRÉSTAMOS PENDIENTES:',
              style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'En curso: ${_pendingLoans!.length}',
                style: TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        ..._pendingLoans!.map((loan) {
          final Map<String, dynamic> lMap = loan is Map<String, dynamic> ? loan : Map<String, dynamic>.from(loan as Map);
          final String code = lMap['codigo'] ?? lMap['loanCode'] ?? 'N/A';
          final String granted = lMap['monto_otorgado'] != null ? 'S/. ${(lMap['monto_otorgado'] as num).toStringAsFixed(2)}' : (lMap['grantedAmount'] ?? 'S/. 0.00');
          final String installment = lMap['cuota_mensual'] != null ? 'S/. ${(lMap['cuota_mensual'] as num).toStringAsFixed(2)}' : (lMap['monthlyInstallment'] ?? 'S/. 0.00');
          final String remaining = lMap['saldo_pendiente'] != null ? 'S/. ${(lMap['saldo_pendiente'] as num).toStringAsFixed(2)}' : (lMap['remainingBalance'] ?? 'S/. 0.00');
          final String responsible = lMap['responsable'] ?? lMap['responsible'] ?? 'No especificado';
          final String dateStr = lMap['fecha_aprobacion'] ?? lMap['approvalDate'] ?? '';
          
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
              color: Theme.of(context).cardColor,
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
                        Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Préstamo Código: $code',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface, fontSize: 13),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'En curso',
                        style: TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                Divider(color: Theme.of(context).dividerColor, height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLoanItemDetail('Monto Otorgado', granted),
                    _buildLoanItemDetail('Cuota Mensual', installment),
                    _buildLoanItemDetail('Saldo Pendiente', remaining),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Aprobación: $formattedDate',
                      style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10),
                    ),
                    Flexible(
                      child: Text(
                        'Resp: $responsible',
                        style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10),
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
        Text(label, style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 9)),
        SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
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
          Text(
            'Seguridad Biométrica',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
          ),
          SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _isBiometricEnabled ? Color(0xFF10B981).withValues(alpha: 0.4) : Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _isBiometricEnabled ? const Color(0xFF10B981).withValues(alpha: 0.15) : Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _biometricIcon,
                    color: _isBiometricEnabled ? const Color(0xFF10B981) : Colors.white60,
                    size: 24,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Acceso por $_biometricLabel',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Iniciar sesión con $_biometricLabel sin ingresar contraseña',
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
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
          SizedBox(height: 20),
        ],

        // 2. Search Preference Card
        Text(
          'Preferencia de Búsqueda',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _preferLocalSearch ? Color(0xFF1691D5).withValues(alpha: 0.4) : Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _preferLocalSearch ? const Color(0xFF1691D5).withValues(alpha: 0.15) : Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.find_in_page_rounded,
                  color: _preferLocalSearch ? const Color(0xFF1691D5) : Colors.white60,
                  size: 24,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Búsqueda Local Primero',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(height: 2),
                    Text(
                      _preferLocalSearch
                        ? 'Revisa datos locales descargados antes de consultar al servidor en línea.'
                        : 'Ignora caché local en línea y consulta directamente al servidor.',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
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
        const SizedBox(height: 12),

        // Lectura automática del QR de boleta (apagado = captcha manual directo)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _qrLecturaAutomatica ? const Color(0xFF1691D5).withValues(alpha: 0.4) : Colors.amberAccent.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (_qrLecturaAutomatica ? const Color(0xFF1691D5) : Colors.amberAccent).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _qrLecturaAutomatica ? Icons.auto_mode_rounded : Icons.keyboard_rounded,
                  color: _qrLecturaAutomatica ? const Color(0xFF1691D5) : Colors.amberAccent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lectura Automática de QR Boleta',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _qrLecturaAutomatica
                        ? 'El captcha de Minedu se resuelve solo; si falla, se pide ingresarlo a mano.'
                        : 'Apagada: al escanear el QR se pide directamente ingresar el captcha a mano.',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _qrLecturaAutomatica,
                activeTrackColor: const Color(0xFF1691D5).withValues(alpha: 0.5),
                activeThumbColor: const Color(0xFF1691D5),
                onChanged: (value) async {
                  final storage = ref.read(secureStorageProvider);
                  await storage.write(key: kBoletaQrAutomaticaKey, value: value.toString());
                  setState(() {
                    _qrLecturaAutomatica = value;
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Modo Evaluacion por Prioridad de Boleta (QR/PDF)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _evaluacionBoletaPrioridad ? const Color(0xFF10B981).withValues(alpha: 0.4) : Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _evaluacionBoletaPrioridad ? const Color(0xFF10B981).withValues(alpha: 0.15) : Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: _evaluacionBoletaPrioridad ? const Color(0xFF10B981) : Colors.white60,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modo Evaluación Boleta QR (Prioridad)',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _evaluacionBoletaPrioridad
                        ? 'Filtra ingresos no permanentes e ignora descuentos posteriores a MultipleCB por jerarquía.'
                        : 'Aplica fórmula tradicional de liquidez sin filtrar conceptos de ingresos ni jerarquía de descuentos.',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _evaluacionBoletaPrioridad,
                activeTrackColor: const Color(0xFF10B981).withValues(alpha: 0.5),
                activeThumbColor: const Color(0xFF10B981),
                onChanged: (value) async {
                  final storage = ref.read(secureStorageProvider);
                  await storage.write(key: 'evaluacion_boleta_prioridad', value: value.toString());
                  ref.invalidate(evaluacionBoletaPrioridadProvider);
                  setState(() {
                    _evaluacionBoletaPrioridad = value;
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Sub-opción: Restar Descuentos de Menor Prioridad (Habilitado solo si Modo Prioridad está activo)
        Opacity(
          opacity: _evaluacionBoletaPrioridad ? 1.0 : 0.45,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (_evaluacionBoletaPrioridad && _restarDescuentosIgnorados)
                    ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
                    : Theme.of(context).dividerColor,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (_evaluacionBoletaPrioridad && _restarDescuentosIgnorados)
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                        : Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.remove_circle_outline_rounded,
                    color: (_evaluacionBoletaPrioridad && _restarDescuentosIgnorados)
                        ? const Color(0xFFF59E0B)
                        : Colors.white60,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Restar Descuentos de Menor Prioridad',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _evaluacionBoletaPrioridad
                            ? (_restarDescuentosIgnorados
                                ? 'Resta a la liquidez los descuentos ubicados debajo de MultipleCB.'
                                : 'Ignora y excluye del cálculo los descuentos ubicados debajo de MultipleCB.')
                            : 'Activa primero el Modo Evaluación por Prioridad para habilitar esta opción.',
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _evaluacionBoletaPrioridad ? _restarDescuentosIgnorados : false,
                  activeTrackColor: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                  activeThumbColor: const Color(0xFFF59E0B),
                  onChanged: _evaluacionBoletaPrioridad
                      ? (value) async {
                          final storage = ref.read(secureStorageProvider);
                          await storage.write(key: 'evaluacion_restar_ignorados', value: value.toString());
                          ref.invalidate(restarDescuentosIgnoradosProvider);
                          setState(() {
                            _restarDescuentosIgnorados = value;
                          });
                        }
                      : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 3. Visual Theme Setting Card
        Text(
          'Apariencia y Tema',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
        ),
        SizedBox(height: 8),
        Consumer(
          builder: (context, ref, child) {
            final themeMode = ref.watch(themeProvider);
            final isDarkMode = themeMode == ThemeMode.dark;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDarkMode 
                          ? const Color(0xFF1691D5).withValues(alpha: 0.15) 
                          : const Color(0xFFF59E0B).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      color: isDarkMode ? const Color(0xFF1691D5) : const Color(0xFFD97706),
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tema Visual',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        SizedBox(height: 2),
                        Text(
                          isDarkMode
                            ? 'Modo Oscuro activado para reducir fatiga visual.'
                            : 'Modo Claro activado para mejor lectura en exteriores.',
                          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: isDarkMode,
                    activeTrackColor: const Color(0xFF1691D5).withValues(alpha: 0.5),
                    activeColor: const Color(0xFF1691D5),
                    onChanged: (value) {
                      ref.read(themeProvider.notifier).toggleTheme();
                    },
                  ),
                ],
              ),
            );
          },
        ),
        SizedBox(height: 20),

        // 4. Credit Evaluation Setting Card
        Text(
          'Configuración de Evaluación',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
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
                child: Icon(
                  Icons.money_off_rounded,
                  color: Color(0xFF1691D5),
                  size: 24,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monto Ingreso No Afecto',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Configurado: S/. ${_montoNoAfectoConfigured.toStringAsFixed(2)}',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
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
                    side: BorderSide(color: Color(0xFF1691D5), width: 1),
                  ),
                ),
                icon: Icon(Icons.edit_rounded, size: 14),
                label: Text('EDITAR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                onPressed: () => _showEditMontoNoAfectoDialog(context),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),

        // 5. Offline Data Setting Card
        Text(
          'Almacenamiento y Datos Offline',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.cloud_download_rounded,
                  color: Color(0xFF1691D5),
                  size: 24,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Descarga Offline por Sede',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Descargar padrón y créditos locales por UGEL.',
                      style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 11),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1691D5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(Icons.download_rounded, size: 14),
                label: Text('ABRIR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const SedesDownloadScreen()),
                  );
                },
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
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 10)),
          SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1691D5), size: 20),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11)),
            Text(value, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildModalDataRow(String label, String value, {Color? valueColor, Color? labelColor, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: labelColor ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Theme.of(context).colorScheme.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildFormulaStepHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4, top: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF1691D5),
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildFormulaRow(String label, String value, {bool isSubtract = false, bool isResult = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isResult ? 11.5 : 11,
                fontWeight: isResult ? FontWeight.bold : FontWeight.normal,
                color: isSubtract ? Colors.redAccent : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isResult ? 12 : 11,
              fontWeight: isResult ? FontWeight.bold : FontWeight.w600,
              color: isSubtract ? Colors.redAccent : (isResult ? const Color(0xFF1691D5) : Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanSkeletonRow({bool short = false}) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: short ? 100.0 : 140.0, height: 10,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              SizedBox(height: 6),
              Container(
                width: short ? 60.0 : 90.0, height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 56, height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF1691D5).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }
}

/// Animated step-by-step progress indicator shown while searching client data.
class _SearchingProgressIndicator extends StatefulWidget {
  // ignore: unused_element
  const _SearchingProgressIndicator();

  @override
  State<_SearchingProgressIndicator> createState() => _SearchingProgressIndicatorState();
}

class _SearchingProgressIndicatorState extends State<_SearchingProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _stepIndex = 0;

  static const _steps = [
    (Icons.manage_search_rounded, 'Buscando en base de datos local...'),
    (Icons.cloud_sync_rounded, 'Consultando servidor en línea...'),
    (Icons.account_balance_rounded, 'Obteniendo datos de UGEL / Planilla...'),
    (Icons.credit_card_rounded, 'Verificando créditos activos...'),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        if (mounted) {
          setState(() {
            _stepIndex = (_stepIndex + 1) % _steps.length;
          });
        }
        _controller.forward();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_stepIndex];
    return Center(
      child: Column(
        children: [
          // Pulsing icon + spinner
          SizedBox(
            width: 56, height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56, height: 56,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF1691D5).withValues(alpha: 0.6),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) => Opacity(
                    opacity: 0.5 + _controller.value * 0.5,
                    child: Icon(
                      step.$1,
                      color: const Color(0xFF1691D5),
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                child: child,
              ),
            ),
            child: Text(
              step.$2,
              key: ValueKey(_stepIndex),
              style: TextStyle(
                color: Color(0xFF1691D5),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 6),
          // Dot progress
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_steps.length, (i) {
              final active = i == _stepIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFF1691D5)
                      : const Color(0xFF1691D5).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
          SizedBox(height: 4),
          Text(
            'Esto puede tardar unos segundos...',
            style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
