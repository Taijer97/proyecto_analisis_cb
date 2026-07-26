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
          backgroundColor: const Color(0xFF1A2235),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.money_off_rounded, color: Color(0xFF1691D5), size: 24),
              SizedBox(width: 10),
              Text(
                'Monto Ingreso No Afecto',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ingresa el monto no afecto que se descontará automáticamente del ingreso total mensual antes de calcular la liquidez disponible.',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Monto No Afecto (S/)',
                  prefixIcon: Icon(Icons.monetization_on_outlined, color: Color(0xFF1691D5)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1691D5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('GUARDAR'),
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
                backgroundColor: const Color(0xFF1A2235),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                ),
                title: Row(
                  children: [
                    const Icon(Icons.system_update_rounded, color: Color(0xFF10B981), size: 28),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Actualización Obligatoria',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (isDownloading) ...[
                        Text(
                          downloadStatus,
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: downloadProgress,
                            color: const Color(0xFF10B981),
                            backgroundColor: Colors.white.withValues(alpha: 0.05),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${(downloadProgress * 100).toInt()}%',
                            style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ] else if (isDownloaded) ...[
                        const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 24),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Descarga completada',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'La nueva versión se ha descargado y está lista para instalar. Si el instalador no se abrió automáticamente, presiona el botón de abajo para iniciarlo de forma manual.',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ] else ...[
                        const Text(
                          'Cambios en esta versión:',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Text(
                              description,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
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
                          foregroundColor: const Color(0xFF202632),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.install_mobile_rounded, size: 18),
                        label: const Text(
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
                          foregroundColor: const Color(0xFF202632),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text(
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
            backgroundColor: const Color(0xFF1A2235),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFF1691D5), width: 1),
            ),
            title: Row(
              children: [
                const Icon(Icons.campaign_rounded, color: Color(0xFF1691D5), size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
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
                    color: Colors.white.withValues(alpha: 0.8),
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
                    foregroundColor: const Color(0xFF202632),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: const Text(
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

    final double montoTotal = _toDouble(_creditData!['monto_total'] ?? _creditData!['credito']?['monto_total']);
    final List cuotasList = _creditData!['historial_cuotas'] ?? [];
    final double cuotaMensual = _getMostFrequentMonthlyQuota(_creditData);
    final double deudaTotal = _toDouble(_creditData!['deuda_total'] ?? _creditData!['credito']?['deuda_total']);

    // Pre-fill from scanned boleta (highest priority)
    final boletaScaneada = ref.read(boletaScaneadaProvider);
    if (boletaScaneada != null) {
      _ingresoController.text = boletaScaneada.totales.totalIngresos.toStringAsFixed(2);
      _descuentoController.text = boletaScaneada.totales.totalDescuentos.toStringAsFixed(2);
      _descuentoCbController.text =
          boletaScaneada.descuentosCooperativaCB > 0
              ? boletaScaneada.descuentosCooperativaCB.toStringAsFixed(2)
              : '';
      // Consumir la boleta para no pre-rellenar dos veces
      ref.read(boletaScaneadaProvider.notifier).clear();
    } else if (_ugelData != null && _ugelData!['bruto'] != null) {

      final double brutoVal = _toDouble(_ugelData!['bruto']);
      _ingresoController.text = brutoVal.toStringAsFixed(2);
      
      if (_ugelData!['liquido'] != null) {
        final double liquidoVal = _toDouble(_ugelData!['liquido']);
        final double descCalculado = (brutoVal - liquidoVal).clamp(0.0, double.infinity);
        _descuentoController.text = descCalculado.toStringAsFixed(2);
      } else {
        _descuentoController.clear();
      }
    } else {
      _ingresoController.clear();
      _descuentoController.clear();
    }
    _descuentoCbController.clear();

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

              // Deduct configured non-taxable amount (e.g., 4350 - 300 = 4050)
              final montoNoAfecto = _montoNoAfectoConfigured;
              final ingresoAjustado = (totalIngreso - montoNoAfecto).clamp(0.0, double.infinity);

              final liquidez = (ingresoAjustado / 2) - (totalDescuento - descuentoMultiplecb);
              final liquidezcr = (ingresoAjustado / 2) - totalDescuento;

              setModalState(() {
                _calculatedLiquidez = liquidez;
                _lastTotalIngreso = totalIngreso;
                _lastMontoNoAfecto = montoNoAfecto;
                _lastIngresoAjustado = ingresoAjustado;

                if (descuentoMultiplecb > 0) {
                  if (liquidez < descuentoMultiplecb) {
                    _evaluationStatus = 'NO TIENE LIQUIDEZ';
                    _evaluationMessage = 'NO TIENE LIQUIDEZ PARA DESCUENTOS';
                    _evaluationColor = Colors.redAccent;
                  } else {
                    _evaluationStatus = 'POSIBLE CRÉDITO';
                    _evaluationMessage = 'Posee descuento vigente con nuestra entidad (MultipleCB). Posible ampliación con límite de +S/. ${liquidezcr.toStringAsFixed(2)}';
                    _evaluationColor = const Color(0xFF1691D5);
                  }
                } else {
                  if (liquidez > 0) {
                    _evaluationStatus = 'APROBADO CON LIQUIDEZ';
                    _evaluationMessage = '¡El cliente cuenta con liquidez disponible para descuento directo!';
                    _evaluationColor = Colors.greenAccent;
                  }
                  else {
                    _evaluationStatus = 'NO TIENE LIQUIDEZ';
                    _evaluationMessage = 'NO TIENE LIQUIDEZ PARA DESCUENTOS';
                    _evaluationColor = Colors.redAccent;
                  }
                }

                
              });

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
                  decoration: const BoxDecoration(
                    color: Color(0xFF202632),
                    borderRadius: BorderRadius.only(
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
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Análisis de Crédito',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white54),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white12, height: 24),

                      // Read-only credit reference data
                      const Text(
                        'DATOS VIGENTES DEL CRÉDITO:',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [const Color(0xFF2C3545), const Color(0xFF202632).withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF1691D5).withOpacity(0.15), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildModalDataRow('Crédito Total:', 'S/. ${montoTotal.toStringAsFixed(2)}'),
                            const Divider(color: Colors.white12, height: 16),
                            _buildModalDataRow('Cuota Mensual:', 'S/. ${cuotaMensual.toStringAsFixed(2)}'),
                            const Divider(color: Colors.white12, height: 16),
                            _buildModalDataRow('Deuda Total:', 'S/. ${deudaTotal.toStringAsFixed(2)}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Inputs
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'EVALUACIÓN DE CAPACIDAD:',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF1691D5),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            ),
                            icon: const Icon(Icons.document_scanner_rounded, size: 16),
                            label: const Text(
                              'Subir Boleta PDF',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const BoletaUploadScreen()),
                              ).then((_) {
                                final boleta = ref.read(boletaScaneadaProvider);
                                if (boleta != null) {
                                  setModalState(() {
                                    _ingresoController.text = boleta.totales.totalIngresos.toStringAsFixed(2);
                                    _descuentoController.text = boleta.totales.totalDescuentos.toStringAsFixed(2);
                                    _descuentoCbController.text = boleta.descuentosCooperativaCB > 0
                                        ? boleta.descuentosCooperativaCB.toStringAsFixed(2)
                                        : '';
                                  });
                                  ref.read(boletaScaneadaProvider.notifier).clear();
                                }
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),


                      // UGEL Status Notice
                      if (_ugelData != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.teal.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.teal.withOpacity(0.25), width: 1.2),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_outline_rounded, color: Colors.teal, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Datos UGEL Sincronizados',
                                      style: TextStyle(color: Colors.teal, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Colaborador: ${_ugelData!['nombres'] ?? ''} ${_ugelData!['apellido_paterno'] ?? ''}\nSueldo Bruto: S/. ${_ugelData!['bruto']}\nPlaza: ${_ugelData!['codigo_plaza'] ?? ''} | IIEE: ${_ugelData!['iiee'] ?? ''}',
                                      style: TextStyle(color: Colors.teal.withOpacity(0.9), fontSize: 10, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.withOpacity(0.25), width: 1.2),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Datos UGEL No Sincronizados',
                                      style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'El cliente no figura contratado para este año en la UGEL local.\nPor favor, ingresa los importes salariales de forma manual.',
                                      style: TextStyle(color: Colors.amber, fontSize: 10, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _ingresoController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Total Ingresos Mensuales (S/)',
                          labelStyle: TextStyle(color: Color(0xFF64748B)),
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
                      const SizedBox(height: 12),
                      TextField(
                        controller: _descuentoController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Total Descuentos en Planilla (S/)',
                          labelStyle: TextStyle(color: Color(0xFF64748B)),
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
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _descuentoCbController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Descuento MultipleCB (S/ - Opcional)',
                                labelStyle: TextStyle(color: Color(0xFF64748B)),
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
                          if (cuotaMensual > 0) ...[
                            const SizedBox(width: 8),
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
                                icon: const Icon(Icons.copy_rounded, size: 16),
                                label: Text(
                                  'S/. ${cuotaMensual.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  _descuentoCbController.text = cuotaMensual.toStringAsFixed(2);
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
                      const SizedBox(height: 20),

                      ElevatedButton.icon(
                        icon: const Icon(Icons.analytics_rounded, size: 18),
                        label: const Text('CALCULAR EVALUACIÓN', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1691D5),
                          foregroundColor: const Color(0xFF202632),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: calculateModalAnalysis,
                      ),
                      const SizedBox(height: 16),

                      // Result Card
                      if (_calculatedLiquidez != null) ...[
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: _evaluationColor!.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _evaluationColor!.withOpacity(0.35), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: _evaluationColor!.withOpacity(0.04),
                                blurRadius: 15,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: _evaluationColor!.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _evaluationStatus == 'NO TIENE LIQUIDEZ'
                                          ? Icons.cancel_rounded
                                          : _evaluationStatus == 'POSIBLE CRÉDITO'
                                              ? Icons.info_rounded
                                              : Icons.check_circle_rounded,
                                      color: _evaluationColor,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _evaluationStatus!,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: _evaluationColor,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                                ),
                                child: Column(
                                  children: [
                                    _buildModalDataRow('Ingreso Mensual Total:', 'S/. ${_lastTotalIngreso.toStringAsFixed(2)}'),
                                    const SizedBox(height: 6),
                                    _buildModalDataRow('(-) Monto No Afecto Config.:', '- S/. ${_lastMontoNoAfecto.toStringAsFixed(2)}'),
                                    const Divider(color: Colors.white12, height: 14),
                                    _buildModalDataRow('(=) Ingreso Base Afecto:', 'S/. ${_lastIngresoAjustado.toStringAsFixed(2)}'),
                                    const SizedBox(height: 6),
                                    _buildModalDataRow('Base Afecta (50% Capacidad):', 'S/. ${(_lastIngresoAjustado / 2).toStringAsFixed(2)}'),
                                    const Divider(color: Colors.white12, height: 14),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Liquidez Disponible:',
                                          style: TextStyle(color: Color(0xFF1691D5), fontSize: 12.5, fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          'S/. ${_calculatedLiquidez!.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _evaluationMessage!,
                                style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.4),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        if (_calculatedLiquidez! > 0) ...[
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add_card_rounded, size: 18),
                            label: const Text('NUEVO CRÉDITO', style: TextStyle(fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent,
                              foregroundColor: const Color(0xFF202632),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              // Close current modal
                              Navigator.pop(context);
                              // Open new credit simulation modal
                              _showNewCreditModal(context, _calculatedLiquidez!, deudaTotal);
                            },
                          ),
                        ],
                      ],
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

  void _showNewCreditModal(BuildContext context, double capacity, double deudaTotal) {
    // Clear controllers
    _montoNuevoController.clear();
    _mesesNuevoController.text = '12'; // Default to 12 months
    _cuotaNuevoController.clear();

    int simulacionMode = 0; // 0 = Monto + Plazo, 1 = Monto + Cuota
    double? calculatedCuota;
    bool isApproved = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final authState = ref.read(authProvider);
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Obtener cuota mensual vigente si el cliente tiene créditos activos
            final List activeCuotas = _creditData?['historial_cuotas'] ?? [];
            final double cuotaVigente = _getMostFrequentMonthlyQuota(_creditData);

            final montoText = _montoNuevoController.text.trim();
            final mesesText = _mesesNuevoController.text.trim();
            final cuotaText = _cuotaNuevoController.text.trim();

            final montoNuevo = double.tryParse(montoText) ?? 0.0;
            int meses = 12;

            if (simulacionMode == 0) {
              meses = int.tryParse(mesesText) ?? 12;
              if (montoNuevo > 0 && meses > 0) {
                calculatedCuota = (deudaTotal + montoNuevo) / meses;
                isApproved = calculatedCuota! <= capacity;
              } else {
                calculatedCuota = null;
                isApproved = false;
              }
            } else {
              final cuotaDeseada = double.tryParse(cuotaText) ?? 0.0;
              if (montoNuevo > 0 && cuotaDeseada > 0) {
                final double rawMonths = (deudaTotal + montoNuevo) / cuotaDeseada;
                meses = rawMonths.ceil(); // Redondear a entero mayor
                if (meses < 1) meses = 1;
                calculatedCuota = cuotaDeseada; // Usar cuota exacta especificada
                isApproved = cuotaDeseada <= capacity; // Validar que la cuota no supere la liquidez
              } else {
                calculatedCuota = null;
                isApproved = false;
              }
            }

            final double totalPagar = deudaTotal + montoNuevo;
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
                  decoration: const BoxDecoration(
                    color: Color(0xFF202632),
                    borderRadius: BorderRadius.only(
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
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Simulador de Nuevo Crédito',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.white54),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const Divider(color: Colors.white12, height: 24),

                        // Reference values
                        const Text(
                          'REFERENCIA DE CAPACIDAD Y DEUDA:',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [const Color(0xFF2C3545), const Color(0xFF202632).withOpacity(0.8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF1691D5).withOpacity(0.15), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildModalDataRow('Liquidez Disponible (Capacidad):', 'S/. ${capacity.toStringAsFixed(2)}'),
                              const Divider(color: Colors.white12, height: 16),
                              _buildModalDataRow('Deuda Actual:', 'S/. ${deudaTotal.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Selector de Modalidad
                        const Text(
                          'MODALIDAD DE SIMULACIÓN:',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Por Plazo (Meses)', style: TextStyle(fontSize: 12))),
                                selected: simulacionMode == 0,
                                selectedColor: const Color(0xFF1691D5),
                                backgroundColor: const Color(0xFF1A2235),
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: simulacionMode == 0 ? Colors.white : Colors.white70,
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
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: const Center(child: Text('Por Cuota Mensual', style: TextStyle(fontSize: 12))),
                                selected: simulacionMode == 1,
                                selectedColor: const Color(0xFF1691D5),
                                backgroundColor: const Color(0xFF1A2235),
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: simulacionMode == 1 ? Colors.white : Colors.white70,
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
                        const SizedBox(height: 20),

                        // Inputs
                        const Text(
                          'DATOS DEL NUEVO CRÉDITO:',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _montoNuevoController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'Monto del Crédito Nuevo (S/)',
                            labelStyle: TextStyle(color: Color(0xFF64748B)),
                            prefixIcon: Icon(Icons.add_business_rounded, color: Color(0xFF1691D5), size: 18),
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                        const SizedBox(height: 12),
                        if (simulacionMode == 0) ...[
                          TextField(
                            controller: _mesesNuevoController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Plazo (Número de Meses)',
                              labelStyle: TextStyle(color: Color(0xFF64748B)),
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
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                    labelText: 'Cuota Mensual Deseada (S/)',
                                    labelStyle: TextStyle(color: Color(0xFF64748B)),
                                    prefixIcon: Icon(Icons.payments_rounded, color: Color(0xFF1691D5), size: 18),
                                  ),
                                  onChanged: (_) => setModalState(() {}),
                                ),
                                                    ),
                              if (cuotaVigente > 0) ...[
                                const SizedBox(width: 8),
                                Tooltip(
                                  message: 'Usar cuota mensual actual del cliente: S/. ${cuotaVigente.toStringAsFixed(2)}',
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1A2235),
                                      foregroundColor: const Color(0xFF1691D5),
                                      side: const BorderSide(color: Color(0xFF1691D5), width: 1.5),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: const Icon(Icons.copy_all_rounded, size: 13),
                                    label: const Text(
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
                        const SizedBox(height: 24),

                        // Result section
                        if (calculatedCuota != null) ...[
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isApproved ? Colors.greenAccent.withOpacity(0.06) : Colors.redAccent.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isApproved ? Colors.greenAccent.withOpacity(0.35) : Colors.redAccent.withOpacity(0.35),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isApproved ? Colors.greenAccent.withOpacity(0.02) : Colors.redAccent.withOpacity(0.02),
                                  blurRadius: 12,
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isApproved ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                      color: isApproved ? Colors.greenAccent : Colors.redAccent,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isApproved ? 'APROBADO' : 'EXCEDE CAPACIDAD',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: isApproved ? Colors.greenAccent : Colors.redAccent,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'Cuota: S/. ${calculatedCuota!.toStringAsFixed(2)}',
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (simulacionMode == 1) ...[
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.amberAccent.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.amberAccent.withOpacity(0.2), width: 1),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          'Plazo Calculado: $meses meses (redondeado)',
                                          style: const TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                        if (hasLastQuotaSmaller) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            'Plan: ${meses - 1} cuotas de S/. ${calculatedCuota!.toStringAsFixed(2)} + 1 cuota final de S/. ${lastQuota.toStringAsFixed(2)}',
                                            style: const TextStyle(color: Color(0xFF10B981), fontSize: 10.5, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                                Text(
                                  simulacionMode == 1 
                                    ? 'Fórmula: Plazo = (Deuda (${deudaTotal.toStringAsFixed(2)}) + Nuevo (${montoNuevo.toStringAsFixed(2)})) / Cuota (${calculatedCuota!.toStringAsFixed(2)}) = ${(totalPagar / calculatedCuota!).toStringAsFixed(2)} meses'
                                    : 'Fórmula: (Deuda (${deudaTotal.toStringAsFixed(2)}) + Monto nuevo (${montoNuevo.toStringAsFixed(2)})) / Meses ($meses) = S/. ${calculatedCuota!.toStringAsFixed(2)}',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isApproved
                                      ? 'La cuota mensual resultante es menor o igual a la liquidez disponible de S/. ${capacity.toStringAsFixed(2)}.'
                                      : 'La cuota mensual resultante supera la liquidez disponible de S/. ${capacity.toStringAsFixed(2)}.',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'VISTA PREVIA DEL REPORTE:',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A2235),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.06)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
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
                                    const Icon(Icons.receipt_long_rounded, color: Color(0xFF1691D5), size: 16),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'REPORTE SIMULADO',
                                      style: TextStyle(color: Color(0xFF1691D5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isApproved ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isApproved ? 'APROBADO' : 'EXCEDE',
                                        style: TextStyle(
                                          color: isApproved ? Colors.greenAccent : Colors.redAccent,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(color: Colors.white12, height: 20),
                                Text(
                                  _generateReportText(
                                    username: authState.username ?? 'Asesor',
                                    dni: _dniSearchController.text.trim(),
                                    cliente: _creditData?['cliente_nombre'] ?? 'Cliente Evaluado',
                                    deudaTotal: deudaTotal,
                                    montoNuevo: montoNuevo,
                                    meses: meses,
                                    cuotaCalculada: calculatedCuota!,
                                    liquidez: capacity,
                                    estado: isApproved ? 'APROBADO' : 'EXCEDE CAPACIDAD',
                                  ),
                                  style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontFamily: 'monospace', height: 1.3),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('COPIAR REPORTE', style: TextStyle(fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1691D5),
                              foregroundColor: const Color(0xFF202632),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              final reportText = _generateReportText(
                                username: authState.username ?? 'Asesor',
                                dni: _dniSearchController.text.trim(),
                                cliente: _creditData?['cliente_nombre'] ?? 'Cliente Evaluado',
                                deudaTotal: deudaTotal,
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
                          const SizedBox(height: 20),
                        ],

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1691D5),
                            foregroundColor: const Color(0xFF202632),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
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
                          child: const Text('CERRAR SIMULACIÓN', style: TextStyle(fontWeight: FontWeight.bold)),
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
              backgroundColor: const Color(0xFF1A2235),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(_biometricIcon, color: const Color(0xFF10B981), size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Asociar $_biometricLabel',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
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
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: usernameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Usuario / DNI',
                      labelStyle: const TextStyle(color: Color(0xFF64748B)),
                      prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF1691D5)),
                      filled: true,
                      fillColor: const Color(0xFF202632),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: 'PIN de Acceso',
                      labelStyle: const TextStyle(color: Color(0xFF64748B)),
                      prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF1691D5)),
                      filled: true,
                      fillColor: const Color(0xFF202632),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('CANCELAR', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  icon: isSubmitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(_biometricIcon, size: 20),
                  label: Text('ESCANEAR ${_biometricLabel.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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
