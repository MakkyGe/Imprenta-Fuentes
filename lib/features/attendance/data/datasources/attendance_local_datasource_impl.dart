import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/attendance_mark.dart';
import '../models/attendance_mark_model.dart';
import './attendance_local_datasource.dart';


class CacheException implements Exception {
  final String message;
  CacheException(this.message);

  @override
  String toString() => 'CacheException: $message';
}

class AttendanceLocalDataSourceImpl implements AttendanceLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _key = 'pending_attendance_marks';

  AttendanceLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> saveRecordLocal(AttendanceMark mark) async {
    try {
      
      final List<AttendanceMark> pending = await getPendingRecords();
      
      
      pending.add(mark);

      
      final List<Map<String, dynamic>> jsonList = pending.map((AttendanceMark entity) {
        
        final model = AttendanceMarkModel.fromEntity(entity);
        return model.toLocalJson();
      }).toList();
      
      
      final success = await sharedPreferences.setString(_key, jsonEncode(jsonList));
      if (!success) {
        throw CacheException('El almacenamiento del dispositivo rechazó la escritura.');
      }
    } catch (e) {
      throw CacheException('Error de hardware al guardar la marca local: $e');
    }
  }

  @override
  Future<List<AttendanceMark>> getPendingRecords() async {
    try {
      final jsonString = sharedPreferences.getString(_key);
      if (jsonString == null) {
        return [];
      }
      
      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
      
      
      return jsonList
          .map<AttendanceMark>((e) => AttendanceMarkModel.fromLocalJson(e as Map<String, dynamic>))
          .toList();
          
    } catch (e) {
      throw CacheException('Error al leer las marcas locales pendientes: $e');
    }
  }

  @override
  Future<void> clearPendingRecords() async {
    try {
      final success = await sharedPreferences.remove(_key);
      
      if (!success && sharedPreferences.containsKey(_key)) {
        throw CacheException('No se pudieron limpiar los registros locales.');
      }
    } catch (e) {
      throw CacheException('Error al limpiar la base de datos local: $e');
    }
  }
}
