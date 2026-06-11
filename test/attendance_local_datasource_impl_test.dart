import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';


import 'package:imprenta_fuentes/features/attendance/domain/entities/attendance_mark.dart';
import 'package:imprenta_fuentes/features/attendance/data/datasources/attendance_local_datasource_impl.dart';

void main() {
  late AttendanceLocalDataSourceImpl dataSource;
  late SharedPreferences sharedPreferences;

  
  setUp(() async {
    
    SharedPreferences.setMockInitialValues({});
    
    sharedPreferences = await SharedPreferences.getInstance();
    dataSource = AttendanceLocalDataSourceImpl(sharedPreferences: sharedPreferences);
  });

  
  final tAttendanceMark = AttendanceMark(
    id: 'test-123',
    userId: '22222222-2',
    timestamp: DateTime(2026, 6, 8, 8, 0),
    type: MarkType.entrada, 
    isSynchronized: false,
  );

  group('AttendanceLocalDataSourceImpl Tests', () {
    
    test('1. Debe retornar una lista vacía cuando no hay marcas guardadas', () async {
      
      final result = await dataSource.getPendingRecords();

      
      expect(result, isEmpty);
    });

    test('2. Debe guardar una marca de asistencia exitosamente', () async {
      
      await dataSource.saveRecordLocal(tAttendanceMark);
      
      
      final result = await dataSource.getPendingRecords();

      
      expect(result.length, equals(1));
      expect(result.first.userId, equals(tAttendanceMark.userId));
      expect(result.first.type, equals(tAttendanceMark.type));
    });

    test('3. Debe acumular varias marcas de asistencia sin sobreescribir la anterior', () async {
      
      final tAttendanceMark2 = AttendanceMark(
    id: 'test-124',
    userId: '22222222-2', 
    timestamp: DateTime(2026, 6, 8, 18, 0),
    type: MarkType.salida,
    isSynchronized: false,
  );

      
      await dataSource.saveRecordLocal(tAttendanceMark);
      await dataSource.saveRecordLocal(tAttendanceMark2);
      
      final result = await dataSource.getPendingRecords();

      
      expect(result.length, equals(2));
    });

    test('4. Debe limpiar los registros pendientes exitosamente', () async {
      
      await dataSource.saveRecordLocal(tAttendanceMark);
      
      
      await dataSource.clearPendingRecords();
      final result = await dataSource.getPendingRecords();

      
      expect(result, isEmpty);
    });
    
  });
}