

import '../entities/attendance_mark.dart';

abstract class AttendanceRepository {
  
  
  Future<AttendanceMark?> getLastRecord(String userId);

  
  Future<void> saveRecord(AttendanceMark mark);
}