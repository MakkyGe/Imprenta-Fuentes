abstract class NetworkInfo {
  /// Retorna verdadero si hay conexión a internet activa.
  Future<bool> get isConnected;

  /// Emite cambios en el estado de conexión (true para conectado, false para desconectado).
  Stream<bool> get onConnectivityChanged;
}
