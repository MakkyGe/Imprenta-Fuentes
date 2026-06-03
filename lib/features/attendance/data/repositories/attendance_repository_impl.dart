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
    // Escuchamos los cambios en el estado de red para sincronizar marcas pendientes
    _networkSubscription = networkInfo.onConnectivityChanged.listen((isConnected) {
      if (isConnected) {
        _syncPendingRecords();
      }
    });
  }

  /// Libera la suscripción a los eventos de red si es destruido
  void dispose() {
    _networkSubscription?.cancel();
  }

  @override
  Future<void> saveRecord(AttendanceMark mark) async {
    final isConnected = await networkInfo.isConnected;
    final model = AttendanceMarkModel.fromEntity(mark);

    if (isConnected) {
      // Marcamos como sincronizada al guardarla directamente en la nube
      final onlineMark = AttendanceMarkModel(
        id: model.id,
        userId: model.userId,
        type: model.type,
        timestamp: model.timestamp,
        isSynchronized: true,
      );
      await remoteDataSource.saveRecord(onlineMark);
    } else {
      // Guardamos localmente indicando que está pendiente de sincronizar
      final offlineMark = AttendanceMarkModel(
        id: model.id,
        userId: model.userId,
        type: model.type,
        timestamp: model.timestamp,
        isSynchronized: false,
      );
      await localDataSource.saveRecordLocal(offlineMark);
    }
  }

  @override
  Future<AttendanceMark?> getLastRecord(String userId) async {
    final isConnected = await networkInfo.isConnected;

    if (isConnected) {
      try {
        final remoteRecord = await remoteDataSource.getLastRecord(userId);
        if (remoteRecord != null) {
          return remoteRecord;
        }
      } catch (e) {
        // En caso de que Firestore falle a pesar de estar conectado (e.g. timeout)
        debugPrint("Error consultando último registro remoto: $e. Consultando base local...");
      }
    }

    // Si está desconectado o falla Firebase, leemos los registros de la cola local
    final localRecords = await localDataSource.getPendingRecords();
    final userLocalRecords = localRecords.where((r) => r.userId == userId).toList();
    if (userLocalRecords.isNotEmpty) {
      // Ordenamos para obtener la más reciente en el tope
      userLocalRecords.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return userLocalRecords.first;
    }

    return null;
  }

  /// Sincroniza marcas almacenadas localmente a Cloud Firestore usando un lote (WriteBatch)
  Future<void> _syncPendingRecords() async {
    try {
      final pending = await localDataSource.getPendingRecords();
      if (pending.isEmpty) return;

      final models = pending.map((e) => AttendanceMarkModel.fromEntity(e)).toList();
      await remoteDataSource.saveBatchRecords(models);
      
      // Si la carga fue exitosa, limpiamos las marcas locales
      await localDataSource.clearPendingRecords();
      debugPrint("Sincronización exitosa en background: ${models.length} marcas registradas en la nube.");
    } catch (e) {
      debugPrint("Sincronización en segundo plano fallida: $e");
    }
  }
}
