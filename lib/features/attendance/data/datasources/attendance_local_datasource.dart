import '../../domain/entities/attendance_mark.dart';

abstract class AttendanceLocalDataSource {
  /// Guarda un registro de asistencia en el almacenamiento local.
  Future<void> saveRecordLocal(AttendanceMark mark);

  /// Retorna la lista de todas las marcas pendientes de sincronizar con Firebase.
  Future<List<AttendanceMark>> getPendingRecords();

  /// Remueve todos los registros pendientes de la persistencia local.
  Future<void> clearPendingRecords();
}
