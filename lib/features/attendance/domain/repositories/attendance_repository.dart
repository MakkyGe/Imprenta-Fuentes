

import '../entities/attendance_mark.dart';

abstract class AttendanceRepository {
  /// Obtiene el último registro de asistencia de un usuario específico.
  /// Retorna nulo si el usuario nunca ha marcado asistencia.
  Future<AttendanceMark?> getLastRecord(String userId);

  /// Guarda un nuevo registro de asistencia.
  Future<void> saveRecord(AttendanceMark mark);
}