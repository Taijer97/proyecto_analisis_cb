// ignore_for_file: invalid_use_of_protected_member
part of 'dashboard_screen.dart';

/// All dialog and modal methods for _DashboardScreenState.
extension DashboardDialogs on _DashboardScreenState {

  void _showEditMontoNoAfectoDialog(BuildContext context) {
    final controller = TextEditingController(
      text: _montoNoAfectoConfigured == _montoNoAfectoConfigured.roundToDouble()
          ? _montoNoAfectoConfigured.toInt().toString()
          : _montoNoAfectoConfigured.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.money_off_rounded, color: Color(0xFF1691D5), size: 24),
              SizedBox(width: 10),
              Text(
                'Monto Ingreso No Afecto',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ingresa el monto no afecto que se descontará automáticamente del ingreso total mensual antes de calcular la liquidez disponible.',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, height: 1.4),
              ),
              SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'Monto No Afecto (S/)',
                  prefixIcon: Icon(Icons.monetization_on_outlined, color: Color(0xFF1691D5)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1691D5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('GUARDAR'),
              onPressed: () async {
                final newAmount = double.tryParse(controller.text.trim());
                if (newAmount != null && newAmount >= 0) {
                  final storage = ref.read(secureStorageProvider);
                  await storage.write(key: 'monto_no_afecto', value: newAmount.toString());
                  if (mounted) {
                    setState(() {
                      _montoNoAfectoConfigured = newAmount;
                    });
                  }
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  CustomAlert.show(
                    context,
                    title: 'Configuración Guardada',
                    message: 'Monto de ingreso no afecto actualizado a S/. ${newAmount.toStringAsFixed(2)}',
                    type: AlertType.success,
                    icon: Icons.check_circle_rounded,
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _checkAppUpdate() async {
    if (_isUpdateDialogOpen) return;
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final localVersionCode = int.tryParse(packageInfo.buildNumber) ?? 1;

      final dioClient = ref.read(dioClientProvider);
      final res = await dioClient.dio.get('/app/version/latest');
      if (res.statusCode == 200 && res.data != null) {
        final data = res.data;
        final int serverVersionCode = data['version_code'];
        final String serverVersionName = data['version_name'];
        final String description = data['description'] ?? 'Nueva versión disponible.';
        final String apkUrl = data['apk_url'];

        if (serverVersionCode > localVersionCode) {
          if (mounted) {
            _showUpdateDialog(serverVersionName, description, apkUrl);
          }
        }
      }
    } catch (e) {
      debugPrint('Dashboard: Error al verificar actualización: $e');
    }
  }

  void _showUpdateDialog(String serverVersionName, String description, String apkUrl) {
    _isUpdateDialogOpen = true;
    bool isDownloading = false;
    bool isDownloaded = false;
    double downloadProgress = 0.0;
    String downloadStatus = 'Preparando descarga...';
    String downloadedApkPath = '';

    showDialog(
      context: context,
      barrierDismissible: false, // Compulsory update
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return PopScope(
              canPop: false, // Disable back button pop
              child: AlertDialog(
                backgroundColor: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Color(0xFF10B981), width: 1.5),
                ),
                title: Row(
                  children: [
                    Icon(Icons.system_update_rounded, color: Color(0xFF10B981), size: 28),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Actualización Obligatoria',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                  ],
                ),
                content: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nueva versión disponible: v$serverVersionName',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 16),
                      if (isDownloading) ...[
                        Text(
                          downloadStatus,
                          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        ),
                        SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: downloadProgress,
                            color: const Color(0xFF10B981),
                            backgroundColor: Theme.of(context).dividerColor,
                            minHeight: 8,
                          ),
                        ),
                        SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${(downloadProgress * 100).toInt()}%',
                            style: TextStyle(
                              color: Color(0xFF10B981),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ] else if (isDownloaded) ...[
                        Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 24),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Descarga completada',
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Text(
                          'La nueva versión se ha descargado y está lista para instalar. Si el instalador no se abrió automáticamente, presiona el botón de abajo para iniciarlo de forma manual.',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ] else ...[
                        Text(
                          'Cambios en esta versión:',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Text(
                              description,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85),
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                actions: [
                  if (isDownloaded)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(Icons.install_mobile_rounded, size: 18),
                        label: Text(
                          'INSTALAR AHORA',
                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8),
                        ),
                        onPressed: () async {
                          try {
                            final openResult = await OpenFilex.open(downloadedApkPath);
                            if (openResult.type != ResultType.done) {
                              throw 'No se pudo abrir el instalador: ${openResult.message}';
                            }
                          } catch (e) {
                            debugPrint('Error al lanzar instalador: $e');
                            if (context.mounted) {
                              CustomAlert.show(
                                context,
                                title: 'Error de instalación',
                                message: 'No se pudo iniciar el instalador. Por favor intenta de nuevo.',
                                type: AlertType.error,
                              );
                            }
                          }
                        },
                      ),
                    )
                  else if (!isDownloading)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(Icons.download_rounded, size: 18),
                        label: Text(
                          'DESCARGAR E INSTALAR',
                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8),
                        ),
                        onPressed: () async {
                          final notificationService = ref.read(notificationServiceProvider);
                          int lastPercent = -1;

                          setState(() {
                            isDownloading = true;
                            downloadProgress = 0.0;
                            downloadStatus = 'Iniciando descarga...';
                          });

                          try {
                            // Request notification permission first
                            await notificationService.requestPermission();

                            // Show progress notification
                            await notificationService.showProgressNotification(
                              id: 999,
                              title: 'Actualización del Aplicativo',
                              body: 'Descargando nueva versión...',
                              progress: 0,
                            );

                            final tempDir = await getTemporaryDirectory();
                            final apkPath = '${tempDir.path}/app-update.apk';

                            // Delete existing file if present
                            final existingFile = File(apkPath);
                            if (await existingFile.exists()) {
                              await existingFile.delete();
                            }

                            final dioClient = ref.read(dioClientProvider);
                            await dioClient.dio.download(
                              apkUrl,
                              apkPath,
                              onReceiveProgress: (received, total) {
                                if (total > 0) {
                                  final double progressPercent = received / total;
                                  final int currentPercent = (progressPercent * 100).toInt();

                                  setState(() {
                                    downloadProgress = progressPercent;
                                    final double receivedMb = received / (1024 * 1024);
                                    final double totalMb = total / (1024 * 1024);
                                    downloadStatus = 'Descargando: ${receivedMb.toStringAsFixed(1)} MB de ${totalMb.toStringAsFixed(1)} MB';
                                  });

                                  if (currentPercent != lastPercent) {
                                    lastPercent = currentPercent;
                                    notificationService.showProgressNotification(
                                      id: 999,
                                      title: 'Actualización del Aplicativo',
                                      body: 'Descargando nueva versión: $currentPercent%',
                                      progress: currentPercent,
                                    );
                                  }
                                }
                              },
                            );

                            setState(() {
                              isDownloading = false;
                              isDownloaded = true;
                              downloadedApkPath = apkPath;
                              downloadProgress = 1.0;
                              downloadStatus = 'Descarga completa. Abriendo instalador...';
                            });

                            // Clear progress and show success notification
                            await notificationService.cancel(999);
                            await notificationService.showNotification(
                              id: 999,
                              title: 'Descarga Completa',
                              body: 'La nueva versión se descargó con éxito y está lista para instalar.',
                            );

                            // Trigger installation via OpenFilex
                            final openResult = await OpenFilex.open(apkPath);
                            if (openResult.type != ResultType.done) {
                              throw 'No se pudo abrir el instalador: ${openResult.message}';
                            }
                          } catch (e) {
                            debugPrint('Error en la descarga del actualizador: $e');
                            
                            // Cancel progress notification
                            await notificationService.cancel(999);

                            setState(() {
                              isDownloading = false;
                              isDownloaded = false;
                              downloadProgress = 0.0;
                            });

                            if (context.mounted) {
                              CustomAlert.show(
                                context,
                                title: 'Error de descarga',
                                message: 'No se pudo completar la descarga. Por favor intenta de nuevo.',
                                type: AlertType.error,
                              );
                            }
                          }
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _checkActiveAnnouncement() async {
    try {
      final storage = ref.read(secureStorageProvider);
      final userIdStr = await storage.read(key: 'user_id');
      if (userIdStr == null) return;
      final userId = int.tryParse(userIdStr);
      if (userId == null) return;

      final dioClient = ref.read(dioClientProvider);
      final res = await dioClient.dio.get('/comunicados/activo', queryParameters: {'usuario_id': userId});
      if (res.statusCode == 200 && res.data != null) {
        final data = res.data;
        final int comunicadoId = data['id'];
        final String titulo = data['titulo'];
        final String mensaje = data['mensaje'];

        if (mounted) {
          _showAnnouncementDialog(comunicadoId, titulo, mensaje, userId);
        }
      }
    } catch (e) {
      debugPrint('Dashboard: Error al buscar comunicados activos: $e');
    }
  }

  void _showAnnouncementDialog(int comunicadoId, String titulo, String mensaje, int userId) {
    showDialog(
      context: context,
      barrierDismissible: false, // Must click button to dismiss
      builder: (context) {
        return PopScope(
          canPop: false, // Disable back button pop
          child: AlertDialog(
            backgroundColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Color(0xFF1691D5), width: 1),
            ),
            title: Row(
              children: [
                Icon(Icons.campaign_rounded, color: Color(0xFF1691D5), size: 28),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: SingleChildScrollView(
                child: Text(
                  mensaje,
                  style: TextStyle(
                    // Color del tema: en modo claro el blanco fijo no se veía sobre el fondo claro
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1691D5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: Text(
                    'MARCAR COMO LEÍDO',
                    style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8),
                  ),
                  onPressed: () async {
                    try {
                      final dioClient = ref.read(dioClientProvider);
                      await dioClient.dio.post('/comunicados/$comunicadoId/leer', queryParameters: {'usuario_id': userId});
                    } catch (e) {
                      debugPrint('Error al marcar comunicado como leído: $e');
                    }
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNotificationDialog(String title, String message) {
    CustomAlert.show(
      context,
      title: title,
      message: message,
      type: AlertType.info,
      icon: Icons.notifications_active_rounded,
    );
  }

  void _showFloatingWelcomeAlert() {
    final username = ref.read(authProvider).username ?? 'Asesor';
    CustomAlert.show(
      context,
      title: '¡Acceso Correcto!',
      message: 'Bienvenido de vuelta, $username',
      type: AlertType.success,
      icon: Icons.waving_hand_rounded,
      duration: const Duration(seconds: 3),
    );
  }

  void _showAnalysisModal(BuildContext context) {
    if (_creditData == null) return;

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

    // Pre-fill from scanned QR boleta (highest priority) or backend UGEL data
    final boletaQr = ref.read(boletaQrProvider);
    if (boletaQr != null) {
      _ingresoController.text = boletaQr.totalIngresos.toStringAsFixed(2);
      _descuentoController.text = boletaQr.totalDescuentos.toStringAsFixed(2);
      if (boletaQr.montoNoAfecto > 0) {
        _montoNoAfectoController.text = boletaQr.montoNoAfecto.toStringAsFixed(2);
      }
      if (boletaQr.descuentoCb > 0) {
        _descuentoCbController.text = boletaQr.descuentoCb.toStringAsFixed(2);
      } else if (cuotaTotalCombinada > 0) {
        _descuentoCbController.text = cuotaTotalCombinada.toStringAsFixed(2);
      } else {
        _descuentoCbController.clear();
      }
      // Consumir la boleta procesada
      ref.read(boletaQrProvider.notifier).clear();
    } else if (_ugelData != null) {
      final double bruto = _toDouble(_ugelData!['bruto']);
      final double liquido = _toDouble(_ugelData!['liquido']);
      if (bruto > 0) {
        _ingresoController.text = bruto.toStringAsFixed(2);
      } else {
        _ingresoController.clear();
      }
      final double descPlanilla = (bruto - liquido).clamp(0.0, double.infinity);
      if (descPlanilla > 0) {
        _descuentoController.text = descPlanilla.toStringAsFixed(2);
      } else {
        _descuentoController.clear();
      }
      if (cuotaTotalCombinada > 0) {
        _descuentoCbController.text = cuotaTotalCombinada.toStringAsFixed(2);
      } else {
        _descuentoCbController.clear();
      }
    } else {
      _ingresoController.clear();
      _descuentoController.clear();
      if (cuotaTotalCombinada > 0) {
        _descuentoCbController.text = cuotaTotalCombinada.toStringAsFixed(2);
      } else {
        _descuentoCbController.clear();
      }
    }

    // Reset calculated state
    _calculatedLiquidez = null;
    _evaluationStatus = null;
    _evaluationMessage = null;
    _evaluationColor = null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            void calculateModalAnalysis() async {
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

              setModalState(() {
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

              // Save calculation offline in sync queue as an audit visit
              final syncEngine = ref.read(syncEngineProvider);
              final storage = ref.read(secureStorageProvider);
              final userIdStr = await storage.read(key: 'user_id');
              final userId = int.tryParse(userIdStr ?? '') ?? 0;

              final payload = {
                'dni': _dniSearchController.text.trim(),
                'cliente': _creditData?['cliente_nombre'] ?? 'Cliente Evaluado',
                'total_ingreso': totalIngreso,
                'total_descuento': totalDescuento,
                'descuento_multiplecb': descuentoMultiplecb,
                'liquidez_calculada': liquidez,
                'estado_evaluacion': _evaluationStatus,
                'fecha_consulta': DateTime.now().toIso8601String().split('.').first,
                'asesor_id': userId,
              };
              syncEngine.queueOfflineAction('visitas', 'INSERT', payload);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SafeArea(
                top: false,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Theme.of(context).dividerColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Análisis de Crédito',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurface),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      Divider(color: Theme.of(context).dividerColor, height: 24),

                      // Read-only credit reference data
                      Text(
                        'DATOS VIGENTES DEL CRÉDITO:',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.3), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            if (cantidadPendientes == 0) ...[
                              _buildModalDataRow('Cuota Mensual Crédito:', 'S/. ${cuotaMensual.toStringAsFixed(2)}'),
                              Divider(color: Theme.of(context).dividerColor, height: 14),
                              _buildModalDataRow('Deuda Total Crédito:', 'S/. ${deudaTotal.toStringAsFixed(2)}'),
                            ] else ...[
                              _buildModalDataRow('Cuota Crédito Base:', 'S/. ${cuotaMensual.toStringAsFixed(2)}'),
                              SizedBox(height: 6),
                              _buildModalDataRow(
                                '(+) Cuota Préstamo Pendiente:',
                                'S/. ${totalCuotaPendientes.toStringAsFixed(2)}',
                                valueColor: Colors.redAccent,
                                labelColor: Colors.redAccent,
                                isBold: true,
                              ),
                              Divider(color: const Color(0xFF1691D5).withValues(alpha: 0.3), height: 16),
                              _buildModalDataRow(
                                '(=) CUOTA TOTAL A CONSOLIDAR:',
                                'S/. ${cuotaTotalCombinada.toStringAsFixed(2)}',
                                valueColor: const Color(0xFF1691D5),
                                labelColor: const Color(0xFF1691D5),
                                isBold: true,
                              ),
                              SizedBox(height: 6),
                              _buildModalDataRow(
                                '(=) DEUDA TOTAL A CONSOLIDAR:',
                                'S/. ${deudaTotalCombinada.toStringAsFixed(2)}',
                                isBold: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 20),

                      // Inputs
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'EVALUACIÓN DE CAPACIDAD:',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),


                      // UGEL Status Notice
                      if (_ugelData != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.teal.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.teal.withValues(alpha: 0.3), width: 1.2),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle_outline_rounded, color: Colors.teal, size: 18),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Datos UGEL Sincronizados',
                                      style: TextStyle(color: Colors.teal, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Colaborador: ${_ugelData!['nombres'] ?? ''} ${_ugelData!['apellido_paterno'] ?? ''}\nSueldo Bruto: S/. ${_ugelData!['bruto']}\nPlaza: ${_ugelData!['codigo_plaza'] ?? ''} | IIEE: ${_ugelData!['iiee'] ?? ''}',
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 10.5, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.withValues(alpha: 0.3), width: 1.2),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.warning_amber_rounded, color: const Color(0xFFD97706), size: 18),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Datos UGEL No Sincronizados',
                                      style: TextStyle(color: const Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'El cliente no figura contratado para este año en la UGEL local.\nPor favor, ingresa los importes salariales de forma manual.',
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 10.5, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _ingresoController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          labelText: 'Total Ingresos Mensuales (S/)',
                          labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                          prefixIcon: Icon(Icons.monetization_on, color: Color(0xFF1691D5), size: 18),
                        ),
                        onChanged: (_) {
                          if (_calculatedLiquidez != null) {
                            setModalState(() {
                              _calculatedLiquidez = null;
                            });
                          }
                        },
                      ),
                      SizedBox(height: 12),
                      TextField(
                        controller: _descuentoController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          labelText: 'Total Descuentos en Planilla (S/)',
                          labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                          prefixIcon: Icon(Icons.remove_circle_outline, color: Color(0xFF1691D5), size: 18),
                        ),
                        onChanged: (_) {
                          if (_calculatedLiquidez != null) {
                            setModalState(() {
                              _calculatedLiquidez = null;
                            });
                          }
                        },
                      ),
                      SizedBox(height: 12),
                      TextField(
                        controller: _montoNoAfectoController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          labelText: 'Ingresos No Afectos / Bonificaciones (S/ - Opcional)',
                          labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                          prefixIcon: Icon(Icons.stars_rounded, color: Color(0xFF1691D5), size: 18),
                        ),
                        onChanged: (_) {
                          if (_calculatedLiquidez != null) {
                            setModalState(() {
                              _calculatedLiquidez = null;
                            });
                          }
                        },
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _descuentoCbController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                              decoration: InputDecoration(
                                labelText: 'Descuento MultipleCB (S/ - Opcional)',
                                labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                                prefixIcon: Icon(Icons.account_balance, color: Color(0xFF1691D5), size: 18),
                              ),
                              onChanged: (_) {
                                if (_calculatedLiquidez != null) {
                                  setModalState(() {
                                    _calculatedLiquidez = null;
                                  });
                                }
                              },
                            ),
                          ),
                          if (cuotaTotalCombinada > 0) ...[
                            SizedBox(width: 8),
                            SizedBox(
                              height: 52,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFF1691D5).withValues(alpha: 0.15),
                                  foregroundColor: const Color(0xFF1691D5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: const Color(0xFF1691D5).withValues(alpha: 0.3)),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                                icon: Icon(Icons.copy_rounded, size: 16),
                                label: Text(
                                  'S/. ${cuotaTotalCombinada.toStringAsFixed(0)}',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  _descuentoCbController.text = cuotaTotalCombinada.toStringAsFixed(2);
                                  if (_calculatedLiquidez != null) {
                                    setModalState(() {
                                      _calculatedLiquidez = null;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 20),

                      ElevatedButton.icon(
                        icon: Icon(Icons.analytics_rounded, size: 18),
                        label: Text('CALCULAR EVALUACIÓN', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1691D5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: calculateModalAnalysis,
                      ),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

  void _showEvaluationResultModal({
    required BuildContext context,
    required double calculatedLiquidez,
    required String evaluationStatus,
    required String evaluationMessage,
    required Color evaluationColor,
    required double deudaTotalCombinada,
    required double totalIngreso,
    required double montoNoAfecto,
    required double ingresoAjustado,
    double totalDescuento = 0.0,
    double descuentoMultiplecb = 0.0,
  }) {
    final bMap = _getBoletaMap(totalIngresos: totalIngreso, totalDescuentos: totalDescuento, descuentoMultiplecb: descuentoMultiplecb);
    BoletaEvaluationResult? priorityEval;
    if (_evaluacionBoletaPrioridad && bMap != null) {
      priorityEval = BoletaPriorityEvaluator.evaluate(
        bMap,
        isPriorityMode: true,
        restarDescuentosIgnorados: _restarDescuentosIgnorados,
      );
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Theme.of(ctx).cardColor,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 460,
            maxHeight: MediaQuery.of(ctx).size.height * 0.88,
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: evaluationColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        calculatedLiquidez > 0 ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                        color: evaluationColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RESULTADO DEL ANÁLISIS DE LIQUIDEZ',
                            style: TextStyle(
                              color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.6),
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            evaluationStatus,
                            style: TextStyle(
                              color: evaluationColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(color: Theme.of(ctx).dividerColor, height: 1),
                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: evaluationColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: evaluationColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    evaluationMessage,
                    style: TextStyle(
                      color: Theme.of(ctx).colorScheme.onSurface,
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Tarjeta con desglose paso a paso de fórmulas y operaciones matemáticas
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(ctx).dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            priorityEval != null ? Icons.bolt_rounded : Icons.calculate_rounded,
                            color: priorityEval != null ? const Color(0xFF10B981) : const Color(0xFF1691D5),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              priorityEval != null
                                  ? 'OPERACIONES DE EVALUACIÓN POR PRIORIDAD'
                                  : 'OPERACIONES DE CÁLCULO TRADICIONAL',
                              style: TextStyle(
                                color: priorityEval != null ? const Color(0xFF10B981) : const Color(0xFF1691D5),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Divider(color: Theme.of(ctx).dividerColor, height: 1),
                      const SizedBox(height: 10),

                      if (priorityEval != null) ...[
                        // === MODO EVALUACIÓN BOLETA QR POR PRIORIDAD ===
                        _buildFormulaStepHeader('PASO 1: Ingreso Válido Neto'),
                        _buildFormulaRow('Ingreso Total Boleta:', 'S/. ${priorityEval.totalIngresos.toStringAsFixed(2)}'),
                        if (priorityEval.ingresosExcluidosMonto > 0) ...[
                          _buildFormulaRow('(-) Ingresos No Permanentes:', '- S/. ${priorityEval.ingresosExcluidosMonto.toStringAsFixed(2)}', isSubtract: true),
                          Padding(
                            padding: const EdgeInsets.only(left: 8, bottom: 4),
                            child: Text(
                              '  • Excluidos: ${priorityEval.ingresosExcluidosDetalle.map((e) => "${e.concepto} (S/. ${e.monto.toStringAsFixed(2)})").join(", ")}',
                              style: const TextStyle(color: Colors.deepOrangeAccent, fontSize: 10.5, fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                        _buildFormulaRow('(=) Ingreso Válido Neto:', 'S/. ${priorityEval.ingresosValidos.toStringAsFixed(2)}', isResult: true),
                        const SizedBox(height: 8),

                        _buildFormulaStepHeader('PASO 2: Descuentos de Ley (Restan al Ingreso)'),
                        _buildFormulaRow('Descuentos por Ley (AFP/ONP/D.L.):', '- S/. ${priorityEval.descuentosLeyMonto.toStringAsFixed(2)}', isSubtract: true),
                        if (priorityEval.descuentosLeyDetalle.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 8, bottom: 4),
                            child: Text(
                              '  • Ley: ${priorityEval.descuentosLeyDetalle.map((d) => "${d.concepto} (S/. ${d.monto.toStringAsFixed(2)})").join(", ")}',
                              style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 10.5),
                            ),
                          ),
                        _buildFormulaRow('(=) Ingreso Neto Remanente:', 'S/. ${priorityEval.ingresoNetoTrasLey.toStringAsFixed(2)}', isResult: true),
                        const SizedBox(height: 8),

                        _buildFormulaStepHeader('PASO 3: Capacidad Base (50% del Neto tras Ley)'),
                        _buildFormulaRow('Fórmula Capacidad:', 'S/. ${priorityEval.ingresoNetoTrasLey.toStringAsFixed(2)} ÷ 2'),
                        _buildFormulaRow('(=) Capacidad Base (50%):', 'S/. ${priorityEval.capacidadBase.toStringAsFixed(2)}', isResult: true),
                        const SizedBox(height: 8),

                        if (priorityEval.descuentosPreviosNoLeyMonto > 0) ...[
                          _buildFormulaStepHeader('PASO 4: Descuentos Previos a MultipleCB (Restan a Capacidad)'),
                          _buildFormulaRow('Descuentos Previos (Superiores):', '- S/. ${priorityEval.descuentosPreviosNoLeyMonto.toStringAsFixed(2)}', isSubtract: true),
                          if (priorityEval.descuentosPreviosNoLeyDetalle.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 8, bottom: 4),
                              child: Text(
                                '  • Descuentos: ${priorityEval.descuentosPreviosNoLeyDetalle.map((d) => "${d.concepto} (S/. ${d.monto.toStringAsFixed(2)})").join(", ")}',
                                style: const TextStyle(color: Colors.orangeAccent, fontSize: 10.5),
                              ),
                            ),
                          const SizedBox(height: 8),
                        ],

                        if (priorityEval.descuentoMultipleCB > 0) ...[
                          _buildFormulaStepHeader(priorityEval.descuentosPreviosNoLeyMonto > 0 ? 'PASO 5: Descuento Cooperativa CB' : 'PASO 4: Descuento Cooperativa CB'),
                          _buildFormulaRow('Retención MultipleCB:', 'S/. ${priorityEval.descuentoMultipleCB.toStringAsFixed(2)}'),
                          const SizedBox(height: 8),
                        ],

                        if (priorityEval.descuentosIgnoradosMonto > 0) ...[
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: priorityEval.restarDescuentosIgnorados
                                  ? Colors.orange.withValues(alpha: 0.1)
                                  : Colors.amber.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: priorityEval.restarDescuentosIgnorados
                                    ? Colors.orange.withValues(alpha: 0.3)
                                    : Colors.amber.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  priorityEval.restarDescuentosIgnorados
                                      ? '🔴 Descuentos de Menor Prioridad Restados (por ajuste):'
                                      : '⚠️ (i) Descuentos Ignorados por Menor Prioridad (Debajo de MultipleCB):',
                                  style: TextStyle(
                                    color: priorityEval.restarDescuentosIgnorados ? Colors.orange : Colors.amber,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'S/. ${priorityEval.descuentosIgnoradosMonto.toStringAsFixed(2)} (${priorityEval.descuentosIgnoradosDetalle.map((d) => "${d.concepto} S/. ${d.monto.toStringAsFixed(2)}").join(", ")})',
                                  style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.8), fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        Divider(color: Theme.of(ctx).dividerColor, height: 12),
                        _buildFormulaStepHeader('PASO FINAL: Fórmula de Liquidez'),
                        Text(
                          () {
                            final eval = priorityEval!;
                            String f = 'Capacidad Base (S/. ${eval.capacidadBase.toStringAsFixed(2)})';
                            if (eval.descuentosPreviosNoLeyMonto > 0) {
                              f += ' - Descuentos Previos (S/. ${eval.descuentosPreviosNoLeyMonto.toStringAsFixed(2)})';
                            }
                            if (eval.descuentoMultipleCB > 0) {
                              f += ' - MultipleCB (S/. ${eval.descuentoMultipleCB.toStringAsFixed(2)})';
                            }
                            if (eval.restarDescuentosIgnorados) {
                              f += ' - Ignorados (S/. ${eval.descuentosIgnoradosMonto.toStringAsFixed(2)})';
                            }
                            return f;
                          }(),
                          style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 10.5, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '(=) Liquidez Disponible:',
                              style: TextStyle(
                                color: Theme.of(ctx).colorScheme.onSurface,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'S/. ${priorityEval.liquidezDisponible.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: evaluationColor,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),

                      ] else ...[
                        // === MODO TRADICIONAL DE EVALUACIÓN ===
                        _buildFormulaStepHeader('PASO 1: Ingreso Ajustado'),
                        _buildFormulaRow('Ingreso Mensual Total:', 'S/. ${totalIngreso.toStringAsFixed(2)}'),
                        _buildFormulaRow('(-) Monto No Afecto Configurado:', '- S/. ${montoNoAfecto.toStringAsFixed(2)}', isSubtract: true),
                        _buildFormulaRow('(=) Ingreso Ajustado Neto:', 'S/. ${ingresoAjustado.toStringAsFixed(2)}', isResult: true),
                        const SizedBox(height: 8),

                        _buildFormulaStepHeader('PASO 2: Base Afecta (50% Capacidad)'),
                        _buildFormulaRow('Fórmula Capacidad:', 'S/. ${ingresoAjustado.toStringAsFixed(2)} ÷ 2'),
                        _buildFormulaRow('(=) Base Afecta Capacidad:', 'S/. ${(ingresoAjustado / 2).toStringAsFixed(2)}', isResult: true),
                        const SizedBox(height: 8),

                        _buildFormulaStepHeader('PASO 3: Descuentos Afectos Tradicionales'),
                        _buildFormulaRow('Total Descuentos Planilla:', 'S/. ${totalDescuento.toStringAsFixed(2)}'),
                        if (descuentoMultiplecb > 0)
                          _buildFormulaRow('(-) Descuento MultipleCB:', '- S/. ${descuentoMultiplecb.toStringAsFixed(2)}', isSubtract: true),
                        _buildFormulaRow('(=) Descuentos Afectos Restados:', 'S/. ${(totalDescuento - descuentoMultiplecb).toStringAsFixed(2)}', isResult: true),
                        const SizedBox(height: 8),

                        Divider(color: Theme.of(ctx).dividerColor, height: 12),
                        _buildFormulaStepHeader('PASO FINAL: Fórmula de Liquidez'),
                        Text(
                          'Base Afecta (S/. ${(ingresoAjustado / 2).toStringAsFixed(2)}) - Descuentos Afectos (S/. ${(totalDescuento - descuentoMultiplecb).toStringAsFixed(2)})',
                          style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 10.5, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '(=) Liquidez Disponible:',
                              style: TextStyle(
                                color: Theme.of(ctx).colorScheme.onSurface,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'S/. ${calculatedLiquidez.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: evaluationColor,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  icon: const Icon(Icons.add_card_rounded, size: 20),
                  label: const Text(
                    'SIMULADOR DE NUEVO CRÉDITO',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, letterSpacing: 0.5),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _showNewCreditModal(context, calculatedLiquidez, deudaTotalCombinada);
                  },
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    'Cerrar',
                    style: TextStyle(
                      color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showNewCreditModal(BuildContext context, double capacity, double deudaTotal) {
    // Clear controllers
    _montoNuevoController.clear();
    _mesesNuevoController.text = '12'; // Default to 12 months
    _cuotaNuevoController.clear();

    int simulacionMode = 0; // 0 = Monto + Plazo, 1 = Monto + Cuota
    double? calculatedCuota;
    bool isApproved = false;
    bool restarUnaCuota = false; // Botón inteligente: Restar 1 cuota mensual (Descuento en +1 mes)
    final List<TextEditingController> extraMontoControllers = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final authState = ref.read(authProvider);
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Obtener cuota mensual vigente si el cliente tiene créditos activos
            final double cuotaVigente = _getMostFrequentMonthlyQuota(_creditData);

            // Sumar cuotas de préstamos pendientes si existen
            double totalCuotaPendientes = 0.0;
            if (_pendingLoans != null && _pendingLoans!.isNotEmpty) {
              for (final loan in _pendingLoans!) {
                totalCuotaPendientes += _toDouble(loan['monto_cuota'] ?? loan['cuota']);
              }
            }
            final double cuotaARestar = cuotaVigente + totalCuotaPendientes;

            final double deudaEfectiva = (restarUnaCuota && cuotaARestar > 0)
                ? (deudaTotal - cuotaARestar).clamp(0.0, double.infinity)
                : deudaTotal;

            final montoText = _montoNuevoController.text.trim();
            final mesesText = _mesesNuevoController.text.trim();
            final cuotaText = _cuotaNuevoController.text.trim();

            double montoNuevo = double.tryParse(montoText) ?? 0.0;
            for (final c in extraMontoControllers) {
              montoNuevo += double.tryParse(c.text.trim()) ?? 0.0;
            }
            int meses = 12;

            if (simulacionMode == 0) {
              meses = int.tryParse(mesesText) ?? 12;
              if (montoNuevo > 0 && meses > 0) {
                calculatedCuota = (deudaEfectiva + montoNuevo) / meses;
                isApproved = calculatedCuota! <= capacity;
              } else {
                calculatedCuota = null;
                isApproved = false;
              }
            } else {
              final cuotaDeseada = double.tryParse(cuotaText) ?? 0.0;
              if (montoNuevo > 0 && cuotaDeseada > 0) {
                final double rawMonths = (deudaEfectiva + montoNuevo) / cuotaDeseada;
                meses = rawMonths.ceil(); // Redondear a entero mayor
                if (meses < 1) meses = 1;
                calculatedCuota = cuotaDeseada; // Usar cuota exacta especificada
                isApproved = cuotaDeseada <= capacity; // Validar que la cuota no supere la liquidez
              } else {
                calculatedCuota = null;
                isApproved = false;
              }
            }

            final double totalPagar = deudaEfectiva + montoNuevo;
            final double cuotaEsperada = calculatedCuota ?? 0.0;
            double lastQuota = cuotaEsperada;
            final bool hasLastQuotaSmaller = meses > 1 && (cuotaEsperada * meses) > totalPagar;
            if (hasLastQuotaSmaller) {
              lastQuota = totalPagar - (cuotaEsperada * (meses - 1));
              if (lastQuota < 0) lastQuota = 0.0;
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SafeArea(
                top: false,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(context).dividerColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Simulador de Nuevo Crédito',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                            ),
                            IconButton(
                              icon: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurface),
                              onPressed: () {
                                for (final c in extraMontoControllers) {
                                  c.dispose();
                                }
                                extraMontoControllers.clear();
                                _montoNuevoController.clear();
                                _mesesNuevoController.clear();
                                _cuotaNuevoController.clear();
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                        Divider(color: Theme.of(context).dividerColor, height: 24),

                        // Reference values
                        Text(
                          'REFERENCIA DE CAPACIDAD Y DEUDA:',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: restarUnaCuota ? const Color(0xFF1691D5) : const Color(0xFF1691D5).withValues(alpha: 0.3),
                              width: restarUnaCuota ? 2.0 : 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildModalDataRow('Liquidez Disponible (Capacidad):', 'S/. ${capacity.toStringAsFixed(2)}'),
                              Divider(color: Theme.of(context).dividerColor, height: 16),
                              _buildModalDataRow('Deuda Actual Original:', 'S/. ${deudaTotal.toStringAsFixed(2)}'),
                              if (cuotaARestar > 0) ...[
                                SizedBox(height: 12),
                                InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      restarUnaCuota = !restarUnaCuota;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: restarUnaCuota
                                          ? const Color(0xFF1691D5).withValues(alpha: 0.15)
                                          : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: restarUnaCuota
                                            ? const Color(0xFF1691D5)
                                            : Theme.of(context).dividerColor,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          restarUnaCuota ? Icons.bolt_rounded : Icons.bolt_outlined,
                                          color: restarUnaCuota ? const Color(0xFF1691D5) : Colors.grey,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '⚡ Descuento en +1 Mes (Restar 1 Cuota)',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Theme.of(context).colorScheme.onSurface,
                                                ),
                                              ),
                                              Text(
                                                'Descontar 1 cuota mensual (-S/. ${cuotaARestar.toStringAsFixed(2)}) a la deuda actual',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Switch(
                                          value: restarUnaCuota,
                                          activeColor: const Color(0xFF1691D5),
                                          onChanged: (val) {
                                            setModalState(() {
                                              restarUnaCuota = val;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (restarUnaCuota) ...[
                                  SizedBox(height: 10),
                                  _buildModalDataRow(
                                    '(-) 1 Cuota Mensual Restada:',
                                    '- S/. ${cuotaARestar.toStringAsFixed(2)}',
                                    valueColor: Colors.amber.shade700,
                                  ),
                                  Divider(color: Theme.of(context).dividerColor, height: 16),
                                  _buildModalDataRow(
                                    '(=) Deuda Ajustada a Simular:',
                                    'S/. ${deudaEfectiva.toStringAsFixed(2)}',
                                    valueColor: const Color(0xFF1691D5),
                                    isBold: true,
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: 20),

                        // Selector de Modalidad
                        Text(
                          'MODALIDAD DE SIMULACIÓN:',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: Center(child: Text('Por Plazo (Meses)', style: TextStyle(fontSize: 12))),
                                selected: simulacionMode == 0,
                                selectedColor: const Color(0xFF1691D5),
                                backgroundColor: Theme.of(context).cardColor,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: simulacionMode == 0 ? Colors.white : Theme.of(context).colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (val) {
                                  if (val) {
                                    setModalState(() {
                                      simulacionMode = 0;
                                    });
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: Center(child: Text('Por Cuota Mensual', style: TextStyle(fontSize: 12))),
                                selected: simulacionMode == 1,
                                selectedColor: const Color(0xFF1691D5),
                                backgroundColor: Theme.of(context).cardColor,
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: simulacionMode == 1 ? Colors.white : Theme.of(context).colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (val) {
                                  if (val) {
                                    setModalState(() {
                                      simulacionMode = 1;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),

                        // Inputs
                        Text(
                          'DATOS DEL NUEVO CRÉDITO:',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _montoNuevoController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                                decoration: InputDecoration(
                                  labelText: extraMontoControllers.isEmpty ? 'Monto del Crédito Nuevo (S/)' : 'Monto 1 (S/)',
                                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                                  prefixIcon: Icon(Icons.add_business_rounded, color: Color(0xFF1691D5), size: 18),
                                ),
                                onChanged: (_) => setModalState(() {}),
                              ),
                            ),
                            SizedBox(width: 8),
                            Tooltip(
                              message: 'Añadir otro monto a la suma total',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  setModalState(() {
                                    extraMontoControllers.add(TextEditingController());
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1691D5).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.3)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add_rounded, color: Color(0xFF1691D5), size: 18),
                                      SizedBox(width: 4),
                                      Text(
                                        'Monto',
                                        style: TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        for (int i = 0; i < extraMontoControllers.length; i++) ...[
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: extraMontoControllers[i],
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                                  decoration: InputDecoration(
                                    labelText: 'Monto ${i + 2} (S/)',
                                    labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                                    prefixIcon: Icon(Icons.add_circle_outline_rounded, color: Color(0xFF1691D5), size: 18),
                                  ),
                                  onChanged: (_) => setModalState(() {}),
                                ),
                              ),
                              SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Eliminar este monto',
                                icon: Icon(Icons.remove_circle_outline_rounded, color: Colors.redAccent, size: 22),
                                onPressed: () {
                                  setModalState(() {
                                    extraMontoControllers[i].dispose();
                                    extraMontoControllers.removeAt(i);
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                        if (extraMontoControllers.isNotEmpty) ...[
                          SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1691D5).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Suma Total de Montos:',
                                  style: TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'S/. ${montoNuevo.toStringAsFixed(2)}',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 12),
                        if (simulacionMode == 0) ...[
                          TextField(
                            controller: _mesesNuevoController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                            decoration: InputDecoration(
                              labelText: 'Plazo (Número de Meses)',
                              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                              prefixIcon: Icon(Icons.calendar_month_rounded, color: Color(0xFF1691D5), size: 18),
                            ),
                            onChanged: (_) => setModalState(() {}),
                          ),
                        ] else ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _cuotaNuevoController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                                  decoration: InputDecoration(
                                    labelText: 'Cuota Mensual Deseada (S/)',
                                    labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                                    prefixIcon: Icon(Icons.payments_rounded, color: Color(0xFF1691D5), size: 18),
                                  ),
                                  onChanged: (_) => setModalState(() {}),
                                ),
                              ),
                              if (cuotaVigente > 0) ...[
                                SizedBox(width: 8),
                                Tooltip(
                                  message: 'Usar cuota mensual actual del cliente: S/. ${cuotaVigente.toStringAsFixed(2)}',
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).cardColor,
                                      foregroundColor: const Color(0xFF1691D5),
                                      side: BorderSide(color: Color(0xFF1691D5), width: 1.5),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: Icon(Icons.copy_all_rounded, size: 13),
                                    label: Text(
                                      'Cuota Vigente',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                    onPressed: () {
                                      setModalState(() {
                                        _cuotaNuevoController.text = cuotaVigente.toStringAsFixed(2);
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                        SizedBox(height: 24),

                        // Result section
                        if (calculatedCuota != null) ...[
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isApproved ? Colors.greenAccent.withValues(alpha: 0.1) : Colors.redAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isApproved ? Colors.greenAccent.withValues(alpha: 0.5) : Colors.redAccent.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isApproved ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                      color: isApproved ? Colors.green : Colors.redAccent,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      isApproved ? 'APROBADO' : 'EXCEDE CAPACIDAD',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: isApproved ? Colors.green : Colors.redAccent,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'Cuota: S/. ${calculatedCuota!.toStringAsFixed(2)}',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                if (simulacionMode == 1) ...[
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.amber.withValues(alpha: 0.3), width: 1),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          'Plazo Calculado: $meses meses (redondeado)',
                                          style: TextStyle(color: const Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                        if (hasLastQuotaSmaller) ...[
                                          SizedBox(height: 2),
                                          Text(
                                            'Plan: ${meses - 1} cuotas de S/. ${calculatedCuota!.toStringAsFixed(2)} + 1 cuota final de S/. ${lastQuota.toStringAsFixed(2)}',
                                            style: TextStyle(color: Color(0xFF059669), fontSize: 10.5, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                ],
                                Text(
                                  simulacionMode == 1 
                                    ? 'Fórmula: Plazo = (Deuda (${deudaEfectiva.toStringAsFixed(2)}) + Nuevo (${montoNuevo.toStringAsFixed(2)})) / Cuota (${calculatedCuota!.toStringAsFixed(2)}) = ${(totalPagar / calculatedCuota!).toStringAsFixed(2)} meses'
                                    : 'Fórmula: (Deuda (${deudaEfectiva.toStringAsFixed(2)}) + Monto nuevo (${montoNuevo.toStringAsFixed(2)})) / Meses ($meses) = S/. ${calculatedCuota!.toStringAsFixed(2)}',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  isApproved
                                      ? 'La cuota mensual resultante es menor o igual a la liquidez disponible de S/. ${capacity.toStringAsFixed(2)}.'
                                      : 'La cuota mensual resultante supera la liquidez disponible de S/. ${capacity.toStringAsFixed(2)}.',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'VISTA PREVIA DEL REPORTE:',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Theme.of(context).dividerColor),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                )
                              ],
                            ),
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.receipt_long_rounded, color: Color(0xFF1691D5), size: 16),
                                    SizedBox(width: 8),
                                    Text(
                                      'REPORTE SIMULADO',
                                      style: TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isApproved ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isApproved ? 'APROBADO' : 'EXCEDE',
                                        style: TextStyle(
                                          color: isApproved ? Colors.green : Colors.redAccent,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(color: Theme.of(context).dividerColor, height: 20),
                                Text(
                                  _generateReportText(
                                    username: authState.username ?? 'Asesor',
                                    dni: _dniSearchController.text.trim(),
                                    cliente: _creditData?['cliente_nombre'] ?? 'Cliente Evaluado',
                                    deudaTotal: deudaTotal,
                                    cuotaRestada: restarUnaCuota ? cuotaARestar : 0.0,
                                    montoNuevo: montoNuevo,
                                    meses: meses,
                                    cuotaCalculada: calculatedCuota!,
                                    liquidez: capacity,
                                    estado: isApproved ? 'APROBADO' : 'EXCEDE CAPACIDAD',
                                  ),
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 11, fontFamily: 'monospace', height: 1.35),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 12),
                          ElevatedButton.icon(
                            icon: Icon(Icons.copy_rounded, size: 18),
                            label: Text('COPIAR REPORTE', style: TextStyle(fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1691D5),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              final reportText = _generateReportText(
                                username: authState.username ?? 'Asesor',
                                dni: _dniSearchController.text.trim(),
                                cliente: _creditData?['cliente_nombre'] ?? 'Cliente Evaluado',
                                deudaTotal: deudaTotal,
                                cuotaRestada: restarUnaCuota ? cuotaARestar : 0.0,
                                montoNuevo: montoNuevo,
                                meses: meses,
                                cuotaCalculada: calculatedCuota!,
                                liquidez: capacity,
                                estado: isApproved ? 'APROBADO' : 'EXCEDE CAPACIDAD',
                              );
                              Clipboard.setData(ClipboardData(text: reportText));
                              CustomAlert.show(
                                context,
                                title: 'Reporte Copiado',
                                message: '¡Reporte copiado al portapapeles! Listo para pegar en WhatsApp o Telegram.',
                                type: AlertType.success,
                                icon: Icons.copy_all_rounded,
                                duration: const Duration(seconds: 3),
                              );
                            },
                          ),
                          SizedBox(height: 20),
                        ],

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1691D5),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            for (final c in extraMontoControllers) {
                              c.dispose();
                            }
                            extraMontoControllers.clear();
                            _montoNuevoController.clear();
                            _mesesNuevoController.clear();
                            _cuotaNuevoController.clear();
                            Navigator.pop(context);
                            CustomAlert.show(
                              context,
                              title: isApproved ? 'Simulación Guardada' : 'Simulación Cerrada',
                              message: isApproved
                                  ? 'Simulación guardada con éxito.'
                                  : 'Simulación cerrada. Excede capacidad del cliente.',
                              type: isApproved ? AlertType.success : AlertType.warning,
                              icon: isApproved ? Icons.save_rounded : Icons.warning_rounded,
                              duration: const Duration(seconds: 3),
                            );
                          },
                          child: Text('CERRAR SIMULACIÓN', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEnrollBiometricModal(BuildContext context) async {
    final storage = ref.read(secureStorageProvider);
    final currentUsername = await storage.read(key: 'username') ?? '';
    final usernameController = TextEditingController(text: currentUsername);
    final passwordController = TextEditingController();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(_biometricIcon, color: const Color(0xFF10B981), size: 28),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Asociar $_biometricLabel',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ingresa tu PIN de acceso para asociar la $_biometricLabel a tu cuenta.',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: usernameController,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Usuario / DNI',
                      labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B))),
                      prefixIcon: Icon(Icons.person_outline_rounded, color: Color(0xFF1691D5)),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: 'PIN de Acceso',
                      labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B))),
                      prefixIcon: Icon(Icons.lock_outline_rounded, color: Color(0xFF1691D5)),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: Text('CANCELAR', style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Color(0xFF64748B)))),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  icon: isSubmitting
                      ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(_biometricIcon, size: 20),
                  label: Text('ESCANEAR ${_biometricLabel.toUpperCase()}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final user = usernameController.text.trim();
                          final pass = passwordController.text.trim();
                          if (user.isEmpty || pass.isEmpty) {
                            CustomAlert.show(
                              context,
                              title: 'PIN Requerido',
                              message: 'Ingresa tu PIN de acceso para vincular tu $_biometricLabel.',
                              type: AlertType.warning,
                              icon: Icons.lock_outline_rounded,
                            );
                            return;
                          }

                          setModalState(() => isSubmitting = true);

                          final biometricService = ref.read(biometricServiceProvider);
                          final authenticated = await biometricService.authenticate(
                            reason: 'Escanea tu $_biometricLabel para asociar la cuenta $user',
                          );

                          if (authenticated) {
                            await biometricService.setBiometricEnabled(true, username: user, password: pass);
                            if (mounted) {
                              setState(() => _isBiometricEnabled = true);
                              Navigator.pop(dialogContext);
                              CustomAlert.show(
                                context,
                                title: '¡$_biometricLabel Vinculada!',
                                message: 'Tu $_biometricLabel fue asociada con éxito. Ya puedes iniciar sesión con ella.',
                                type: AlertType.success,
                                icon: _biometricIcon,
                              );
                            }
                          } else {
                            setModalState(() => isSubmitting = false);
                          }
                        },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
