import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/providers/providers.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../data/jamuywasi_offline_service.dart';
import '../data/sede_download_manager.dart';

class SedesDownloadScreen extends ConsumerStatefulWidget {
  const SedesDownloadScreen({super.key});

  @override
  ConsumerState<SedesDownloadScreen> createState() => _SedesDownloadScreenState();
}

class _SedesDownloadScreenState extends ConsumerState<SedesDownloadScreen> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _sedesList = [
    {'id': 1, 'nombre': 'Pucallpa (Central)', 'etiqueta': 'UGELU'},
    {'id': 2, 'nombre': 'Atalaya', 'etiqueta': 'UGELAT'},
    {'id': 3, 'nombre': 'Satipo', 'etiqueta': 'UGEL-SATIPO'},
    {'id': 4, 'nombre': 'Puerto Bermúdez', 'etiqueta': 'UGEL-BERMU-OXA'},
    {'id': 6, 'nombre': 'Pichanaqui', 'etiqueta': 'UGEL-PICHANA'},
    {'id': 7, 'nombre': 'Purús', 'etiqueta': 'UGEL PURUS'},
    {'id': 8, 'nombre': 'Coronel Portillo', 'etiqueta': 'CP'},
  ];

  Map<String, dynamic> _metadata = {};
  bool _isLoadingSedes = false;
  bool _isOnline = true;
  StreamSubscription? _connectivitySubscription;
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _initConnectivity();
    _loadMetadata();
    _fetchSedesFromBackend();
  }

  void _initConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _updateOnlineStatus(results);

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      _updateOnlineStatus(results);
    });
  }

  void _updateOnlineStatus(List<ConnectivityResult> results) {
    final bool hasConnection = results.any((r) => r != ConnectivityResult.none);
    if (mounted && _isOnline != hasConnection) {
      setState(() {
        _isOnline = hasConnection;
      });
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _loadMetadata() async {
    final meta = await JamuywasiOfflineService.getMetadata();
    if (mounted) {
      setState(() {
        _metadata = meta;
      });
    }
  }

  Future<void> _fetchSedesFromBackend() async {
    setState(() => _isLoadingSedes = true);
    try {
      final dioClient = ref.read(dioClientProvider);
      final response = await dioClient.dio.get('/sedes');
      if (response.statusCode == 200 && response.data is List) {
        final list = (response.data as List).map<Map<String, dynamic>>((e) => {
          'id': e['id'],
          'nombre': e['nombre'].toString(),
          'etiqueta': e['etiqueta'].toString(),
        }).toList();

        if (list.isNotEmpty && mounted) {
          setState(() {
            _sedesList = list;
          });
        }
      }
    } catch (e) {
      debugPrint('No se pudieron cargar sedes dinámicas: $e');
    } finally {
      if (mounted) setState(() => _isLoadingSedes = false);
    }
  }

  String _formatDate(String? isoString) {
    if (isoString == null) return 'Nunca';
    try {
      final dt = DateTime.parse(isoString);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoString;
    }
  }

  void _showConfirmForceReset(BuildContext context, WidgetRef ref, String convenio, String sedeNombre) async {
    final confirmed = await CustomConfirmDialog.show(
      context,
      title: '¿Forzar Reinicio?',
      message: 'Se cancelará cualquier tarea de descarga activa para la sede $sedeNombre y se iniciará una nueva solicitud desde cero.',
      confirmLabel: 'Reiniciar',
      cancelLabel: 'Cancelar',
      icon: Icons.refresh_rounded,
      iconColor: Colors.redAccent,
      confirmColor: Colors.redAccent,
    );
    if (confirmed) {
      ref.read(sedeDownloadProvider.notifier).forceResetAndDownload(convenio, sedeNombre);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Map<String, DownloadTaskState>>(sedeDownloadProvider, (previous, next) {
      _loadMetadata();
    });
    final downloadTasks = ref.watch(sedeDownloadProvider);

    // Filter sedes when offline: ONLY show sedes that have downloaded cache
    final displayedSedes = _isOnline
        ? _sedesList
        : _sedesList.where((s) {
            final etiqueta = s['etiqueta'] as String;
            final sedeMeta = _metadata[etiqueta] as Map<String, dynamic>?;
            final int total = sedeMeta?['total'] as int? ?? 0;
            final bool isDownloading = downloadTasks[etiqueta]?.isDownloading == true;
            return total > 0 || isDownloading;
          }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Animated Background
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _BackgroundPainter(animationValue: _bgController.value),
                );
              },
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Custom Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).colorScheme.onSurface, size: 20),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Descarga Offline por Sede',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: Color(0xFF1691D5)),
                          onPressed: () {
                            _loadMetadata();
                            if (_isOnline) _fetchSedesFromBackend();
                          },
                          tooltip: 'Actualizar lista',
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Info Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Theme.of(context).dividerColor),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1691D5).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.cloud_download_rounded, color: Color(0xFF1691D5), size: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Cooperativa CB - Datos Offline',
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _isOnline
                                          ? 'Las descargas se ejecutan en segundo plano. Puedes salir de esta pantalla y usar la app mientras se descargan los créditos.'
                                          : 'Estás en modo sin conexión. Se muestran únicamente las sedes almacenadas en este dispositivo.',
                                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65), fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),

                        // Offline Indicator Banner if offline
                        if (!_isOnline) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.wifi_off_rounded, color: Colors.amber, size: 20),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Modo Offline: Mostrando ${displayedSedes.length} de ${_sedesList.length} sedes guardadas.',
                                    style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),
                        ],

                        Text(
                          _isOnline ? 'Sedes Disponibles para Sincronizar' : 'Sedes Almacenadas Offline',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),

                        if (_isLoadingSedes && _isOnline)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24.0),
                              child: CircularProgressIndicator(color: Color(0xFF1691D5)),
                            ),
                          )
                        else if (displayedSedes.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.wifi_off_rounded, color: Colors.amber, size: 48),
                                const SizedBox(height: 14),
                                Text(
                                  'Sin Sedes Guardadas',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No hay datos de sedes descargadas en este teléfono.\nConéctate a internet para realizar la primera descarga por sede.',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65), fontSize: 12),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: displayedSedes.length,
                            itemBuilder: (context, index) {
                              final sede = displayedSedes[index];
                              final nombre = sede['nombre'] as String;
                              final etiqueta = sede['etiqueta'] as String;

                              final task = downloadTasks[etiqueta];
                              final bool isDownloading = task?.isDownloading == true;
                              final double progress = task?.progress ?? 0.0;
                              final int procesados = task?.procesados ?? 0;
                              final int total = task?.total ?? 0;
                              final String statusMsg = task?.message ?? '';

                              final sedeMeta = _metadata[etiqueta] as Map<String, dynamic>?;
                              final int totalDescargado = sedeMeta?['total'] as int? ?? 0;
                              final String fechaDescarga = _formatDate(sedeMeta?['fecha']?.toString());
                              final bool hasCache = totalDescargado > 0;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isDownloading
                                        ? const Color(0xFF1691D5)
                                        : hasCache
                                            ? const Color(0xFF10B981).withValues(alpha: 0.4)
                                            : Theme.of(context).dividerColor,
                                    width: isDownloading ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: isDownloading
                                                ? const Color(0xFF1691D5).withValues(alpha: 0.15)
                                                : hasCache
                                                    ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                                    : Theme.of(context).dividerColor.withValues(alpha: 0.5),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            isDownloading
                                                ? Icons.cloud_sync_rounded
                                                : hasCache
                                                    ? Icons.store_rounded
                                                    : Icons.store_outlined,
                                            color: isDownloading
                                                ? const Color(0xFF1691D5)
                                                : hasCache
                                                    ? const Color(0xFF10B981)
                                                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                nombre,
                                                style: TextStyle(
                                                  color: Theme.of(context).colorScheme.onSurface,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Convenio: $etiqueta',
                                                style: const TextStyle(
                                                  color: Color(0xFF1691D5),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isDownloading)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1691D5).withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: const Color(0xFF1691D5).withValues(alpha: 0.5)),
                                            ),
                                            child: Text(
                                              task?.message == 'En espera...'
                                                  ? 'En espera'
                                                  : (total > 0 ? '$procesados / $total' : 'Conectando...'),
                                              style: const TextStyle(
                                                color: Color(0xFF1691D5),
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          )
                                        else if (hasCache)
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  '$totalDescargado créditos',
                                                  style: const TextStyle(
                                                    color: Color(0xFF10B981),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              if (sedeMeta?['ugel_total'] != null) ...[
                                                const SizedBox(height: 4),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFF1691D5).withValues(alpha: 0.2),
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: Text(
                                                    '${sedeMeta?['ugel_total']} plazas',
                                                    style: const TextStyle(
                                                      color: Color(0xFF1691D5),
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          )
                                        else
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              'Pendiente',
                                              style: TextStyle(
                                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),

                                    if (hasCache && !isDownloading)
                                      Text(
                                        'Última sync: $fechaDescarga',
                                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 11),
                                      ),

                                    // Download Progress Bar & Counter
                                    if (isDownloading) ...[
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              statusMsg.isNotEmpty ? statusMsg : 'Descargando créditos...',
                                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 12),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Text(
                                            '${(progress * 100).toInt()}%',
                                            style: const TextStyle(
                                              color: Color(0xFF1691D5),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: progress,
                                          backgroundColor: Theme.of(context).dividerColor,
                                          color: const Color(0xFF1691D5),
                                          minHeight: 8,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Tooltip(
                                                message: 'Detener descarga',
                                                child: InkWell(
                                                  borderRadius: BorderRadius.circular(20),
                                                  onTap: () {
                                                    ref.read(sedeDownloadProvider.notifier).stopDownload(etiqueta);
                                                  },
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(6.0),
                                                    child: Icon(
                                                      Icons.stop_circle_rounded, 
                                                      color: Colors.orangeAccent, 
                                                      size: 22,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Tooltip(
                                                message: 'Forzar reinicio',
                                                child: InkWell(
                                                  borderRadius: BorderRadius.circular(20),
                                                  onTap: () {
                                                    _showConfirmForceReset(context, ref, etiqueta, nombre);
                                                  },
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(6.0),
                                                    child: Icon(
                                                      Icons.refresh_rounded, 
                                                      color: Colors.redAccent, 
                                                      size: 22,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'Progreso: $procesados / $total archivos',
                                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 11, fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ] else ...[
                                      if (task != null && (task.error != null || task.message == 'Error al descargar')) ...[
                                        const SizedBox(height: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.red.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 16),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  task.error != null ? 'Error: ${task.error}' : 'Descarga interrumpida.',
                                                  style: const TextStyle(color: Colors.redAccent, fontSize: 11),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              TextButton(
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.redAccent,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                ),
                                                onPressed: () {
                                                  _showConfirmForceReset(context, ref, etiqueta, nombre);
                                                },
                                                child: const Text('Forzar Reinicio', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: hasCache 
                                                ? [Theme.of(context).cardColor, Theme.of(context).cardColor]
                                                : [const Color(0xFF1691D5), const Color(0xFF1691D5).withValues(alpha: 0.8)],
                                          ),
                                          borderRadius: BorderRadius.circular(10),
                                          border: hasCache ? Border.all(color: const Color(0xFF1691D5)) : null,
                                        ),
                                        child: ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            shadowColor: Colors.transparent,
                                            foregroundColor: hasCache ? Theme.of(context).colorScheme.onSurface : Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                          ),
                                          icon: Icon(
                                            hasCache ? Icons.sync_rounded : Icons.cloud_download_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            _isOnline
                                                ? (hasCache ? 'Re-sincronizar Créditos' : 'Descargar Créditos')
                                                : 'Datos Guardados Offline',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                          onPressed: _isOnline
                                              ? () {
                                                  ref.read(sedeDownloadProvider.notifier).startDownload(etiqueta, nombre);
                                                }
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final double animationValue;

  _BackgroundPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center1 = Offset(
      size.width * 0.2 + math.sin(animationValue * math.pi * 2) * 50,
      size.height * 0.3 + math.cos(animationValue * math.pi * 2) * 50,
    );
    final center2 = Offset(
      size.width * 0.8 + math.cos(animationValue * math.pi * 2) * 50,
      size.height * 0.7 + math.sin(animationValue * math.pi * 2) * 50,
    );

    final paint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1691D5).withValues(alpha: 0.15),
          const Color(0xFF1691D5).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center1, radius: 250));

    final paint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.10),
          const Color(0xFF10B981).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center2, radius: 200));

    canvas.drawCircle(center1, 250, paint1);
    canvas.drawCircle(center2, 200, paint2);
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
