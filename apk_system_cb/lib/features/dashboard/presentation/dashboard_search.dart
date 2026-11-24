// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// Search-related methods for _DashboardScreenState.
extension DashboardSearch on _DashboardScreenState {

  /// Abre la pantalla de escaneo QR de boletas de pago Minedu/UGEL
  /// y procesa automáticamente el DNI escaneado si se detecta.
  Future<void> _openQrScanner() async {
    final scanned = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const BoletaQrScannerScreen()),
    );

    if (scanned == true && mounted) {
      final boleta = ref.read(boletaQrProvider);
      if (boleta != null && boleta.dni.isNotEmpty) {
        _dniSearchController.text = boleta.dni;
        await _queryDniOnline();
      }
    }
  }

  /// Limpia por completo la búsqueda actual, boletas escaneadas, resultados y cálculos
  /// para permitir comenzar una nueva consulta desde cero.
  void _resetSearchAndState() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _dniSearchController.clear();
      _ingresoController.clear();
      _descuentoController.clear();
      _montoNoAfectoController.clear();
      _descuentoCbController.clear();
      _montoNuevoController.clear();
      _mesesNuevoController.clear();
      _cuotaNuevoController.clear();

      _searchResults = null;
      _creditData = null;
      _clientInfo = null;
      _ugelData = null;
      _searchError = null;

      _calculatedLiquidez = null;
      _evaluationStatus = null;
      _evaluationMessage = null;
      _evaluationColor = null;

      _pendingLoans = null;
      _isLoadingPendingLoans = false;
      _isSearching = false;
    });

    ref.read(boletaScaneadaProvider.notifier).clear();
    ref.read(boletaQrProvider.notifier).clear();

    CustomAlert.show(
      context,
      title: 'Consulta Limpiada',
      message: 'Se han limpiado los datos cargados. Puedes ingresar un nuevo DNI o subir/escanear una boleta.',
      type: AlertType.info,
      icon: Icons.cleaning_services_rounded,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _queryDniOnline() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final dni = _dniSearchController.text.trim();
    if (dni.isEmpty) {
      CustomAlert.show(
        context,
        title: 'DNI Requerido',
        message: 'Por favor ingresa un DNI válido para realizar la búsqueda.',
        type: AlertType.warning,
        icon: Icons.badge_rounded,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    setState(() {
      _isSearching = true;
      _searchError = null;
      _creditData = null;
      _searchResults = null;
      _clientInfo = null;
      _ugelData = null;
      _calculatedLiquidez = null;
      _evaluationStatus = null;
      _pendingLoans = null;
      _isLoadingPendingLoans = false;
    });

    // Modo Offline: búsqueda 100% en local
    if (!_isOnline) {
      await _searchLocalDniOnly(dni);
      return;
    }

    // Modo Online
    if (_preferLocalSearch) {
      // 1. Intentar local primero
      final bool localFound = await _tryLocalSearch(dni);
      if (localFound) {
        // La caché descargada puede estar desactualizada (p. ej. un contrato nuevo
        // emitido después de la descarga): se refresca en segundo plano con el servidor.
        _tryOnlineSearch(dni, silencioso: true);
        return;
      }

      // 2. Si no hay local, buscar en el servidor
      final bool onlineFound = await _tryOnlineSearch(dni);
      if (onlineFound) return;

      if (mounted) {
        setState(() {
          _searchError = 'No se encontró el DNI $dni localmente ni en el servidor.';
          _isSearching = false;
        });
      }
    } else {
      // Búsqueda exclusiva en el servidor (backend)
      final bool onlineFound = await _tryOnlineSearch(dni);
      if (onlineFound) return;

      if (mounted) {
        setState(() {
          _searchError = 'No se encontró el DNI $dni en el servidor en línea.';
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _searchLocalDniOnly(String dni) async {
    final bool localFound = await _tryLocalSearch(dni);
    if (!localFound && mounted) {
      setState(() {
        _searchError = 'No se encontró el DNI $dni en las sedes descargadas offline.';
        _isSearching = false;
      });
    }
  }

  Future<bool> _tryLocalSearch(String dni) async {
    try {
      final offlineMatches = await JamuywasiOfflineService.searchOfflineByDni(dni);
      if (offlineMatches.isNotEmpty && mounted) {
        final offlineMatch = offlineMatches.first;
        setState(() {
          _searchResults = offlineMatches;
          _creditData = offlineMatch;

          // Real Jamuywasi structure: {consulta, credito:{cliente, dni,...}, resumen_cuotas, historial_cuotas}
          final creditoInner = offlineMatch['credito'] as Map<String, dynamic>? ?? {};
          final clienteDni = offlineMatch['dni']?.toString()
              ?? creditoInner['dni']?.toString()
              ?? offlineMatch['consulta']?['dni']?.toString()
              ?? '';
          final clienteNombre = offlineMatch['cliente_nombre']?.toString()
              ?? creditoInner['cliente']?.toString()
              ?? 'Cliente Offline';

          _clientInfo = {
            'nombres': clienteNombre,
            'dni': clienteDni,
            'codigo_modular': offlineMatch['ugel_data']?['codmod']
                ?? creditoInner['codigo_modular']
                ?? '',
            'email': '',
          };
          _ugelData = offlineMatch['ugel_data'] != null
              ? Map<String, dynamic>.from(offlineMatch['ugel_data'])
              : null;
          _searchError = null;
          _isSearching = false;
        });
        _fetchJamuywasiPendingLoans(dni);
        CustomAlert.show(
          context,
          title: 'Búsqueda Local',
          message: 'Datos recuperados de la base de datos local (Offline).',
          type: AlertType.success,
          icon: Icons.storage_rounded,
          duration: const Duration(seconds: 3),
        );
        return true;
      }
    } catch (e) {
      debugPrint('Error buscando localmente: $e');
    }
    return false;
  }

  /// Consulta el servidor. Con [silencioso] solo reemplaza lo que ya muestra la
  /// búsqueda local (sin alertas ni cambiar el estado de carga) y solo si el
  /// DNI consultado sigue siendo el que está en pantalla.
  Future<bool> _tryOnlineSearch(String dni, {bool silencioso = false}) async {
    try {
      final dioClient = ref.read(dioClientProvider);
      final response = await dioClient.dio.get('/sync/query/$dni');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['success'] == true) {
          // Los contratos que el origen ya no devuelve (NO_VIGENTE) no se muestran,
          // aunque el servidor consultado todavía no los filtre.
          final creditos = (data['creditos'] as List)
              .where((c) => c is! Map || c['estado']?.toString().toUpperCase() != 'NO_VIGENTE')
              .toList();
          if (creditos.isNotEmpty) {
            if (silencioso) {
              if (!mounted || _dniSearchController.text.trim() != dni || _searchResults == null) return false;
              setState(() {
                _searchResults = creditos;
                final String nombresSrv = data['cliente']?['nombres']?.toString() ?? '';
                if (nombresSrv.isNotEmpty && !nombresSrv.startsWith('Cliente')) {
                  _clientInfo = Map<String, dynamic>.from(data['cliente']);
                }
                if (data['ugel_data'] != null) _ugelData = Map<String, dynamic>.from(data['ugel_data']);
                _creditData = Map<String, dynamic>.from(creditos.first);
              });
              return true;
            }
            if (mounted) {
              setState(() {
                _searchResults = creditos;
                _clientInfo = data['cliente'] != null ? Map<String, dynamic>.from(data['cliente']) : null;
                _ugelData = data['ugel_data'] != null ? Map<String, dynamic>.from(data['ugel_data']) : null;
                if (_clientInfo != null && _ugelData != null) {
                  final String nombresCli = _clientInfo!['nombres']?.toString() ?? '';
                  if (nombresCli.isEmpty || nombresCli.startsWith('Cliente')) {
                    if (_ugelData!['nombres'] != null) {
                      _clientInfo!['nombres'] = _ugelData!['nombres'];
                      _clientInfo!['apellidos'] = '${_ugelData!['apellido_paterno'] ?? ''} ${_ugelData!['apellido_materno'] ?? ''}'.trim();
                    }
                  }
                }
                _creditData = Map<String, dynamic>.from(creditos.first);
                _isSearching = false;
               });
               _fetchJamuywasiPendingLoans(dni);
               CustomAlert.show(
                 context,
                 title: 'Búsqueda en Línea',
                 message: 'Créditos y datos del servidor recuperados con éxito.',
                 type: AlertType.success,
                 icon: Icons.cloud_done_rounded,
                 duration: const Duration(seconds: 3),
               );
             }
             return true;
           }
         }
       }
     } catch (e) {
       debugPrint('Error consultando servidor: $e');
     }
     return false;
   }

  Future<void> _fetchJamuywasiPendingLoans(String dni) async {
    if (!_isOnline) {
      if (mounted) {
        setState(() {
          _pendingLoans = [];
          _isLoadingPendingLoans = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoadingPendingLoans = true;
        _pendingLoans = null;
      });
    }

    try {
      final response = await http.get(
        Uri.parse('https://gnsis-api.jamuywasi.com/api/prestamos/$dni?por_pagina=200&estado=En%20curso'),
        headers: {
          'Content-Type': 'application/json',
          'accept': 'application/json',
          'x-api-key': '8598a641a090cf8cb71b2e5a918e9adf',
          'User-Agent': 'SystemCreditApp/1.0',
        },
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true) {
          List content = [];
          if (body['prestamos'] is List) {
            content = body['prestamos'];
          } else if (body['data'] != null && body['data']['data'] != null) {
            content = body['data']['data']['content'] ?? [];
          }
          final filtered = content.where((loan) => loan['estado'] == 'En curso' || loan['loanStatus1Desc'] == 'En curso').toList();
          if (mounted) {
            setState(() {
              _pendingLoans = filtered;
              _isLoadingPendingLoans = false;
            });
          }
          return;
        }
      }
    } catch (e) {
      debugPrint('Error consultando préstamos pendientes de Cooperativa CB: $e');
    }

    if (mounted) {
      setState(() {
        _pendingLoans = [];
        _isLoadingPendingLoans = false;
      });
    }
  }

  void _copyCreditToClipboard(Map<String, dynamic> cMap) {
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
          : 'No especificado';
    }
    final clientDni = _clientInfo?['dni'] ?? _dniSearchController.text.trim();
    final id = cMap['id'] == 0 ? "NUEVO CLIENTE" : (cMap['id']?.toString() ?? 'N/A');
    final double total = _toDouble(cMap['monto_total'] ?? cMap['credito']?['monto_total']);
    final double debt = _toDouble(cMap['deuda_total'] ?? cMap['credito']?['deuda_total']);
    final String status = cMap['estado']?.toString() ?? cMap['credito']?['estado']?.toString() ?? 'PENDIENTE';
    final String convenio = cMap['convenio']?.toString() ?? cMap['credito']?['convenio']?.toString() ?? 'CP';
    final int plazo = _toInt(cMap['numero_cuotas'] ?? cMap['credito']?['plazo'], 0);
    
    final List cuotas = cMap['historial_cuotas'] ?? [];
    final double cuotaMensual = _getMostFrequentMonthlyQuota(cMap);
    
    // Calcular monto pagado y progreso
    final double paid = (total - debt).clamp(0.0, total);
    final double progressPct = total > 0 ? (paid / total) * 100 : 0.0;
    
    final buffer = StringBuffer();
    buffer.writeln('📋 *REPORTE DETALLADO DE CRÉDITO* 📋');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('👤 *Cliente:* $clientName');
    buffer.writeln('🪪 *DNI:* $clientDni');
    buffer.writeln('🏢 *Convenio/Sede:* $convenio');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('🆔 *Crédito ID:* $id');
    buffer.writeln('📊 *Estado:* ${status.toUpperCase()}');
    buffer.writeln('💵 *Credito Total:* S/. ${total.toStringAsFixed(2)}');
    buffer.writeln('📉 *Deuda Pendiente:* S/. ${debt.toStringAsFixed(2)}');
    buffer.writeln('📈 *Monto Pagado:* S/. ${paid.toStringAsFixed(2)} (${progressPct.toStringAsFixed(1)}%)');
    buffer.writeln('📅 *Plazo:* $plazo meses');
    buffer.writeln('💰 *Cuota Mensual:* S/. ${cuotaMensual.toStringAsFixed(2)}');
    
    if (cuotas.isNotEmpty) {
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━');
      buffer.writeln('📅 *Cronograma / Cuotas:*');
      int cuotasPagadas = 0;
      int cuotasPendientes = 0;
      
      for (var cuota in cuotas) {
        final Map<String, dynamic> qMap = cuota is Map<String, dynamic> ? cuota : Map<String, dynamic>.from(cuota as Map);
        final String estadoCuota = qMap['estado']?.toString() ?? 'FALTANTE';
        
        if (estadoCuota.toUpperCase() == 'COBRADA' || estadoCuota.toUpperCase() == 'CANCELADO') {
          cuotasPagadas++;
        } else {
          cuotasPendientes++;
        }
      }
      buffer.writeln('✅ Pagadas: $cuotasPagadas cuotas');
      buffer.writeln('⏳ Pendientes: $cuotasPendientes cuotas');
    }
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('📱 _Generado desde App Sistema Crédito CB_');

    Clipboard.setData(ClipboardData(text: buffer.toString()));

    CustomAlert.show(
      context,
      title: 'Reporte Copiado',
      message: '¡Reporte de crédito copiado! Listo para pegar en WhatsApp.',
      type: AlertType.success,
      icon: Icons.copy_all_rounded,
      duration: const Duration(seconds: 3),
    );
  }
}
