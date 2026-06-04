import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/attendance_mark.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/usecases/register_attendance_usecase.dart';

class AttendanceViewModel extends ChangeNotifier {
  final RegisterAttendanceUseCase registerAttendanceUseCase;
  final AttendanceRepository repository;
  final NetworkInfo networkInfo;

  bool _isLoading = false;
  bool _isOffline = false;
  AttendanceMark? _lastMark;
  String? _errorMessage;
  String? _successMessage;

  StreamSubscription<bool>? _connectivitySubscription;

  AttendanceViewModel({
    required this.registerAttendanceUseCase,
    required this.repository,
    required this.networkInfo,
  }) {
    _initNetworkMonitoring();
  }

  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  AttendanceMark? get lastMark => _lastMark;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Inicializa el monitoreo del estado de conexión de red
  Future<void> _initNetworkMonitoring() async {
    // Verificación del estado inicial de conexión
    _isOffline = !(await networkInfo.isConnected);
    notifyListeners();

    // Escuchar cambios subsiguientes
    _connectivitySubscription = networkInfo.onConnectivityChanged.listen((isConnected) {
      _isOffline = !isConnected;
      notifyListeners();
    });
  }

  /// Carga el último registro de asistencia de la base de datos (local o remota)
  Future<void> loadLastMark(String userId) async {
    try {
      _lastMark = await repository.getLastRecord(userId);
      notifyListeners();
    } catch (e) {
      debugPrint("Error al cargar la última marca: $e");
    }
  }

  /// Ejecuta el caso de uso para marcar Entrada o Salida
  Future<bool> registerPunch(String userId, MarkType type) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await registerAttendanceUseCase(userId: userId, newMarkType: type);
      _successMessage = type == MarkType.entrada
          ? "Marca de Entrada registrada correctamente."
          : "Marca de Salida registrada correctamente.";
      
      // Volvemos a consultar la última marca para refrescar la pantalla
      await loadLastMark(userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
