import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/boleta_qr_models.dart';

class BoletaQrNotifier extends Notifier<BoletaDatos?> {
  @override
  BoletaDatos? build() => null;

  void setBoleta(BoletaDatos? boleta) {
    state = boleta;
  }

  void clear() {
    state = null;
  }
}

final boletaQrProvider =
    NotifierProvider<BoletaQrNotifier, BoletaDatos?>(BoletaQrNotifier.new);
