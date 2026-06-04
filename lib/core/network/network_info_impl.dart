import 'dart:async';
import 'dart:io';
import 'network_info.dart';

class NetworkInfoImpl implements NetworkInfo {
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  Timer? _timer;
  bool _lastState = true;

  NetworkInfoImpl() {
    // Verificación periódica del estado de red cada 5 segundos para simular reactividad
    _timer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final current = await isConnected;
      if (current != _lastState) {
        _lastState = current;
        _controller.add(current);
      }
    });
  }

  @override
  Future<bool> get isConnected async {
    try {
      // Intentamos resolver un servidor DNS público rápido para verificar conexión real
      final result = await InternetAddress.lookup('dns.google').timeout(const Duration(seconds: 2));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  /// Método para limpiar recursos si es necesario
  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
