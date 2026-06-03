import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/attendance_mark.dart';
import '../models/attendance_mark_model.dart';
import './attendance_local_datasource.dart';

class AttendanceLocalDataSourceImpl implements AttendanceLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _key = 'pending_attendance_marks';

  AttendanceLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> saveRecordLocal(AttendanceMark mark) async {
    final pending = await getPendingRecords();
    pending.add(mark);

    final jsonList = pending.map((e) => AttendanceMarkModel.fromEntity(e).toLocalJson()).toList();
    await sharedPreferences.setString(_key, jsonEncode(jsonList));
  }

  @override
  Future<List<AttendanceMark>> getPendingRecords() async {
    final jsonString = sharedPreferences.getString(_key);
    if (jsonString == null) {
      return [];
    }
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((e) => AttendanceMarkModel.fromLocalJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> clearPendingRecords() async {
    await sharedPreferences.remove(_key);
  }
}
