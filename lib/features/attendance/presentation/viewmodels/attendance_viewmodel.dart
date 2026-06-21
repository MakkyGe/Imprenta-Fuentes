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
  List<AttendanceMark> _allAttendanceRecords = [];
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
  List<AttendanceMark> get allAttendanceRecords => _allAttendanceRecords;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<void> _initNetworkMonitoring() async {
    _isOffline = !(await networkInfo.isConnected);
    notifyListeners();

    _connectivitySubscription = networkInfo.onConnectivityChanged.listen((isConnected) {
      _isOffline = !isConnected;
      notifyListeners();
    });
  }

  Future<void> loadLastMark(String userId) async {
    try {
      _lastMark = await repository.getLastRecord(userId);
      notifyListeners();
    } catch (e) {
      debugPrint("Error al cargar la última marca: $e");
    }
  }

  Future<void> loadStaffAttendance() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _allAttendanceRecords = await repository.getStaffRecords();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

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