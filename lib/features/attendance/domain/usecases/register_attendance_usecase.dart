

import '../entities/attendance_mark.dart';
import '../repositories/attendance_repository.dart';
import '../../../../core/errors/attendance_exceptions.dart';

class RegisterAttendanceUseCase {
  final AttendanceRepository repository;

  RegisterAttendanceUseCase(this.repository);

  Future<void> call({required String userId, required MarkType newMarkType}) async {
    // Estandarizamos la hora actual a UTC inmediatamente para evitar problemas de zona horaria
    final nowUtc = DateTime.now().toUtc();

    // 1. Consultar la última marca del usuario
    final lastMark = await repository.getLastRecord(userId);

    // Validar que no se pueda registrar salida sin una entrada previa
    if (newMarkType == MarkType.salida) {
      if (lastMark == null || lastMark.type == MarkType.salida) {
        throw CheckInRequiredException();
      }
    }

    // Si existe una marca anterior, aplicamos las reglas de negocio
    if (lastMark != null) {
      
      //Validar que hayan pasado al menos 2 minutos (120 segundos)
      final lastMarkUtc = lastMark.timestamp.toUtc();
      final differenceInSeconds = nowUtc.difference(lastMarkUtc).inSeconds;
      
      if (differenceInSeconds < 120) {
        throw CooldownException();
      }

      //Impedir marcas de entrada consecutivas
      if (lastMark.type == MarkType.entrada && newMarkType == MarkType.entrada) {
        throw ConsecutivePunchException();
      }
    }

    // Si pasamos los filtros (o si es la primera vez que marca), creamos la entidad
    final newAttendanceRecord = AttendanceMark(
      id: '', // El ID real lo generará la capa Data (Firebase o base local)
      userId: userId,
      type: newMarkType,
      timestamp: nowUtc,
    );

    // 2. Enviar a guardar a través del contrato del repositorio
    await repository.saveRecord(newAttendanceRecord);
  }
}