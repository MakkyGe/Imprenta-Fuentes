import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/attendance_mark.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_local_datasource.dart';
import '../datasources/attendance_remote_datasource.dart';
import '../models/attendance_mark_model.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;
  final AttendanceLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  StreamSubscription<bool>? _networkSubscription;

  AttendanceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  }) {
    if (!kIsWeb) {
      _networkSubscription = networkInfo.onConnectivityChanged.listen((isConnected) {
        if (isConnected) {
          _syncPendingRecords();
        }
      });
    }
  }

  void dispose() {
    _networkSubscription?.cancel();
  }

  @override
  Future<void> saveRecord(AttendanceMark mark) async {
    final isConnected = kIsWeb ? true : await networkInfo.isConnected;
    final model = AttendanceMarkModel.fromEntity(mark);

    if (isConnected) {
      final onlineMark = AttendanceMarkModel(
        id: model.id,
        userId: model.userId,
        type: model.type,
        timestamp: DateTime.now().toUtc(),
        isSynchronized: true,
      );
      await remoteDataSource.saveRecord(onlineMark);
    } else {
      final offlineMark = AttendanceMarkModel(
        id: model.id,
        userId: model.userId,
        type: model.type,
        timestamp: DateTime.now().toUtc(),
        isSynchronized: false,
      );
      await localDataSource.saveRecordLocal(offlineMark);
    }
  }

  @override
  Future<AttendanceMark?> getLastRecord(String userId) async {
    final isConnected = kIsWeb ? true : await networkInfo.isConnected;

    if (isConnected) {
      try {
        final remoteRecord = await remoteDataSource.getLastRecord(userId);
        if (remoteRecord != null) {
          return remoteRecord;
        }
      } catch (e) {
        debugPrint("Error consultando último registro remoto: $e. Consultando base local...");
      }
    }

    final localRecords = await localDataSource.getPendingRecords();
    final userLocalRecords = localRecords.where((r) => r.userId == userId).toList();
    if (userLocalRecords.isNotEmpty) {
      userLocalRecords.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return userLocalRecords.first;
    }

    return null;
  }

  @override
  Future<List<AttendanceMark>> getStaffRecords() async {
    final isConnected = kIsWeb ? true : await networkInfo.isConnected;

    if (isConnected) {
      try {
        return await remoteDataSource.getStaffRecords();
      } catch (e) {
        debugPrint("Error al obtener asistencia remota del personal: $e. Consultando respaldo local...");
      }
    }
    
    return await localDataSource.getPendingRecords();
  }

  Future<void> _syncPendingRecords() async {
    try {
      final pending = await localDataSource.getPendingRecords();
      if (pending.isEmpty) return;

      final models = pending.map((e) => AttendanceMarkModel.fromEntity(e)).toList();
      await remoteDataSource.saveBatchRecords(models);
      
      await localDataSource.clearPendingRecords();
      debugPrint("Sincronización exitosa en background: ${models.length} marcas registradas en la nube.");
    } catch (e) {
      debugPrint("Sincronización en segundo plano fallida: $e");
    }
  }
}