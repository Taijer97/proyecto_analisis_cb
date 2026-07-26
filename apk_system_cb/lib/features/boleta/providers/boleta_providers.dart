import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/boleta_model.dart';

/// Provider que guarda la última boleta escaneada confirmada por el usuario.
/// Es consumido por el modal de análisis de liquidez en el dashboard.
final boletaScaneadaProvider = NotifierProvider<BoletaScaneadaNotifier, BoletaModel?>(
  BoletaScaneadaNotifier.new,
);

class BoletaScaneadaNotifier extends Notifier<BoletaModel?> {
  @override
  BoletaModel? build() => null;

  void set(BoletaModel boleta) => state = boleta;
  void clear() => state = null;
}

/// Provider del estado de la pantalla de escaneo.
final boletaScanStateProvider =
    NotifierProvider<BoletaScanNotifier, BoletaScanState>(
  BoletaScanNotifier.new,
);

// ---------------------------------------------------------------------------
// Estado de la pantalla de escaneo
// ---------------------------------------------------------------------------

class BoletaScanState {
  final bool isProcessing;
  final String? errorMessage;
  final BoletaModel? result;
  final BoletaValidationResult? validation;

  const BoletaScanState({
    this.isProcessing = false,
    this.errorMessage,
    this.result,
    this.validation,
  });

  BoletaScanState copyWith({
    bool? isProcessing,
    String? errorMessage,
    BoletaModel? result,
    BoletaValidationResult? validation,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return BoletaScanState(
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      result: clearResult ? null : (result ?? this.result),
      validation: clearResult ? null : (validation ?? this.validation),
    );
  }
}

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

class BoletaScanNotifier extends Notifier<BoletaScanState> {
  @override
  BoletaScanState build() => const BoletaScanState();

  void setProcessing(bool value) {
    state = state.copyWith(isProcessing: value, clearError: true);
  }

  void setResult(BoletaModel boleta, BoletaValidationResult validation) {
    state = state.copyWith(
      isProcessing: false,
      result: boleta,
      validation: validation,
      clearError: true,
    );
  }

  void setError(String message) {
    state = state.copyWith(
      isProcessing: false,
      errorMessage: message,
      clearResult: true,
    );
  }

  void reset() {
    state = const BoletaScanState();
  }
}
