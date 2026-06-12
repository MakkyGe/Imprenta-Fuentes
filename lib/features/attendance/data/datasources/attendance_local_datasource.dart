import '../../domain/entities/attendance_mark.dart';

abstract class AttendanceLocalDataSource {
  
  Future<void> saveRecordLocal(AttendanceMark mark);

  
  Future<List<AttendanceMark>> getPendingRecords();

  
  Future<void> clearPendingRecords();
}
