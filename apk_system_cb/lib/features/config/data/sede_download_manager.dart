import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/providers/providers.dart';
import 'jamuywasi_offline_service.dart';

class DownloadTaskState {
  final String convenio;
  final String sedeNombre;
  final String taskId;
  final bool isDownloading;
  final double progress; // 0.0 to 1.0
  final int procesados;
  final int total;
  final String message;
  final bool isCompleted;
  final String? error;

  DownloadTaskState({
    required this.convenio,
    required this.sedeNombre,
    this.taskId = '',
    this.isDownloading = false,
    this.progress = 0.0,
    this.procesados = 0,
    this.total = 0,
    this.message = '',
    this.isCompleted = false,
    this.error,
  });

  DownloadTaskState copyWith({
    String? taskId,
    bool? isDownloading,
    double? progress,
    int? procesados,
    int? total,
    String? message,
    bool? isCompleted,
    String? error,
  }) {
    return DownloadTaskState(
      convenio: convenio,
      sedeNombre: sedeNombre,
      taskId: taskId ?? this.taskId,
      isDownloading: isDownloading ?? this.isDownloading,
      progress: progress ?? this.progress,
      procesados: procesados ?? this.procesados,
      total: total ?? this.total,
      message: message ?? this.message,
      isCompleted: isCompleted ?? this.isCompleted,
      error: error,
    );
  }
}

class SedeDownloadNotifier extends Notifier<Map<String, DownloadTaskState>> {
  // Queue of downloads to run sequentially: MapEntry(convenio, SedeNombre)
  final List<MapEntry<String, String>> _queue = [];

  @override
  Map<String, DownloadTaskState> build() {
    // Check secure storage for any interrupted active download and resume it automatically on app startup
    Future.microtask(() => _checkAndResumeInterruptedDownload());
    return {};
  }

  Future<void> _checkAndResumeInterruptedDownload() async {
    final storage = ref.read(secureStorageProvider);
    try {
      final jobId = await storage.read(key: 'interrupted_download_job_id');
      final convenio = await storage.read(key: 'interrupted_download_convenio');
      final sedeNombre = await storage.read(key: 'interrupted_download_sede_nombre');

      if (jobId != null && convenio != null && sedeNombre != null) {
        debugPrint('Detectado descarga interrumpida en inicio: $convenio ($jobId). Resumiendo...');
        startDownload(convenio, sedeNombre, existingJobId: jobId);
      }
    } catch (e) {
      debugPrint('Error comprobando descargas interrumpidas: $e');
    }
  }

  Future<void> startDownload(String convenio, String sedeNombre, {String? existingJobId}) async {
    // If already downloading, ignore duplicate trigger
    if (state[convenio]?.isDownloading == true && state[convenio]?.message != 'En espera...') return;
    if (_queue.any((e) => e.key == convenio)) return;

    // Check if there is an active downloading task (excluding this one)
    final active = activeTask;
    if (active != null && active.convenio != convenio) {
      if (!_queue.any((e) => e.key == convenio)) {
        _queue.add(MapEntry(convenio, sedeNombre));
      }
      state = {
        ...state,
        convenio: DownloadTaskState(
          convenio: convenio,
          sedeNombre: sedeNombre,
          isDownloading: true,
          progress: 0.0,
          message: 'En espera...',
        ),
      };
      debugPrint('SedeDownloadNotifier: Descarga de $convenio en cola (activo: ${active.convenio}).');
      return;
    }

    final notificationService = ref.read(notificationServiceProvider);
    
    // Request permission for local notifications (Android 13+ and iOS)
    await notificationService.requestPermission();

    final notificationId = convenio.hashCode;

    final taskId = const Uuid().v4();
    // Set initial state
    final initialTask = DownloadTaskState(
      convenio: convenio,
      sedeNombre: sedeNombre,
      taskId: taskId,
      isDownloading: true,
      progress: 0.05,
      procesados: 0,
      total: 0,
      message: existingJobId != null ? 'Reconectando con descarga anterior...' : 'Iniciando conexión...',
    );

    state = {...state, convenio: initialTask};

    // Show initial progress notification
    await notificationService.showProgressNotification(
      id: notificationId,
      title: 'Descargando Sede $sedeNombre',
      body: existingJobId != null ? 'Reconectando con descarga anterior...' : 'Iniciando conexión...',
      progress: 5,
    );

    try {
      await JamuywasiOfflineService.downloadSedeCreditos(
        convenio: convenio,
        taskId: taskId,
        existingJobId: existingJobId,
        onJobStarted: (jobId) async {
          final storage = ref.read(secureStorageProvider);
          await storage.write(key: 'interrupted_download_job_id', value: jobId);
          await storage.write(key: 'interrupted_download_convenio', value: convenio);
          await storage.write(key: 'interrupted_download_sede_nombre', value: sedeNombre);
        },
        onProgress: ({
          required double progress,
          required String message,
          required int procesados,
          required int total,
        }) {
          final current = state[convenio];
          if (current != null) {
            state = {
              ...state,
              convenio: current.copyWith(
                progress: progress,
                message: message,
                procesados: procesados,
                total: total,
                isDownloading: true,
              ),
            };

            // Update progress in the system notification
            final int pct = (progress * 100).toInt();
            notificationService.showProgressNotification(
              id: notificationId,
              title: 'Descargando Sede $sedeNombre',
              body: total > 0 ? '$message ($procesados de $total)' : message,
              progress: pct > 100 ? 100 : pct,
            );
          }
        },
      );

      final completed = state[convenio];
      if (completed != null) {
        state = {
          ...state,
          convenio: completed.copyWith(
            isDownloading: false,
            isCompleted: true,
            progress: 1.0,
            message: 'Completado',
          ),
        };
      }

      // Clear interrupted download info from secure storage on successful completion
      final storage = ref.read(secureStorageProvider);
      await storage.delete(key: 'interrupted_download_job_id');
      await storage.delete(key: 'interrupted_download_convenio');
      await storage.delete(key: 'interrupted_download_sede_nombre');

      // Dismiss progress notification and show success notification
      await notificationService.cancel(notificationId);
      await notificationService.showNotification(
        id: notificationId + 1000,
        title: 'Descarga Completada ✅',
        body: 'Sede $sedeNombre descargada con éxito. Ya puedes trabajar offline.',
      );
    } catch (e) {
      debugPrint('Error en descargas en segundo plano ($convenio): $e');
      final bool isAborted = e.toString().contains('detenida por el usuario');
      
      final failed = state[convenio];
      if (failed != null) {
        state = {
          ...state,
          convenio: failed.copyWith(
            isDownloading: false,
            isCompleted: false,
            error: isAborted ? null : e.toString(),
            message: isAborted ? 'Cancelado' : 'Error al descargar',
          ),
        };
      }

      // Clear interrupted download info from secure storage on failure
      final storage = ref.read(secureStorageProvider);
      await storage.delete(key: 'interrupted_download_job_id');
      await storage.delete(key: 'interrupted_download_convenio');
      await storage.delete(key: 'interrupted_download_sede_nombre');

      // Dismiss progress notification
      await notificationService.cancel(notificationId);

      // Only show error notification if it wasn't cancelled by the user
      if (!isAborted) {
        await notificationService.showNotification(
          id: notificationId + 2000,
          title: 'Error de Descarga ❌',
          body: 'No se pudieron descargar los datos de la sede $sedeNombre.',
        );
      }
    } finally {
      _processNextInQueue();
    }
  }

  Future<void> stopDownload(String convenio) async {
    // Check if the task is in the queue
    final queueIndex = _queue.indexWhere((e) => e.key == convenio);
    if (queueIndex != -1) {
      _queue.removeAt(queueIndex);
      final current = state[convenio];
      if (current != null) {
        state = {
          ...state,
          convenio: current.copyWith(
            isDownloading: false,
            message: 'Cancelado',
          ),
        };
      }
      debugPrint('SedeDownloadNotifier: Descarga de $convenio eliminada de la cola.');
      return;
    }

    JamuywasiOfflineService.cancelDownload(convenio);
    
    // Clear secure storage variables for this specific convenio as it is cancelled by the user
    final storage = ref.read(secureStorageProvider);
    await storage.delete(key: 'interrupted_download_job_id');
    await storage.delete(key: 'interrupted_download_convenio');
    await storage.delete(key: 'interrupted_download_sede_nombre');

    // Update state to show cancellation in progress immediately
    final current = state[convenio];
    if (current != null) {
      state = {
        ...state,
        convenio: current.copyWith(
          isDownloading: false,
          message: 'Cancelando...',
        ),
      };
    }
  }

  Future<void> forceResetAndDownload(String convenio, String sedeNombre) async {
    // 0. Cancel active download task if any to prevent duplicate processes
    JamuywasiOfflineService.cancelDownload(convenio);

    // Also remove from queue if present
    _queue.removeWhere((e) => e.key == convenio);

    final storage = ref.read(secureStorageProvider);
    final notificationService = ref.read(notificationServiceProvider);

    // 1. Cancel the active notification if any
    final notificationId = convenio.hashCode;
    await notificationService.cancel(notificationId);

    // 2. Clear secure storage variables for this specific convenio
    await storage.delete(key: 'interrupted_download_job_id');
    await storage.delete(key: 'interrupted_download_convenio');
    await storage.delete(key: 'interrupted_download_sede_nombre');

    // 3. Reset state for this convenio
    state = {
      ...state,
      convenio: DownloadTaskState(
        convenio: convenio,
        sedeNombre: sedeNombre,
        taskId: '',
        isDownloading: false,
        progress: 0.0,
        procesados: 0,
        total: 0,
        message: 'Reiniciando...',
      )
    };

    // 4. Small delay to ensure state resets before triggering fresh download
    await Future.delayed(const Duration(milliseconds: 150));
    await startDownload(convenio, sedeNombre);
  }

  // Get active background downloading task if any (excluding queued tasks)
  DownloadTaskState? get activeTask {
    for (var task in state.values) {
      if (task.isDownloading && task.message != 'En espera...') return task;
    }
    return null;
  }

  void _processNextInQueue() {
    if (_queue.isNotEmpty) {
      final nextTask = _queue.removeAt(0);
      debugPrint('SedeDownloadNotifier: Iniciando descarga en cola para ${nextTask.key} (${nextTask.value})');
      startDownload(nextTask.key, nextTask.value);
    }
  }
}

final sedeDownloadProvider = NotifierProvider<SedeDownloadNotifier, Map<String, DownloadTaskState>>(
  SedeDownloadNotifier.new,
);
