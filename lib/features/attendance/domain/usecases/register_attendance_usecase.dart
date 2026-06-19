

import '../entities/attendance_mark.dart';
import '../repositories/attendance_repository.dart';
import '../../../../core/errors/attendance_exceptions.dart';

class RegisterAttendanceUseCase {
  final AttendanceRepository repository;

  RegisterAttendanceUseCase(this.repository);

  Future<void> call({required String userId, required MarkType newMarkType}) async {
    
    final nowUtc = DateTime.now().toUtc();

    
    final lastMark = await repository.getLastRecord(userId);

    
    if (newMarkType == MarkType.salida) {
      if (lastMark == null || lastMark.type == MarkType.salida) {
        throw CheckInRequiredException();
      }
    }

    
    if (lastMark != null) {
      
      
      final lastMarkUtc = lastMark.timestamp.toUtc();
      final differenceInSeconds = nowUtc.difference(lastMarkUtc).inSeconds;
      
      if (differenceInSeconds < 120) {
        throw CooldownException();
      }

      
      if (lastMark.type == MarkType.entrada && newMarkType == MarkType.entrada) {
        throw ConsecutivePunchException();
      }
    }

    
    final newAttendanceRecord = AttendanceMark(
      id: '', 
      userId: userId,
      type: newMarkType,
      timestamp: nowUtc,
    );

    
    await repository.saveRecord(newAttendanceRecord);
  }
}