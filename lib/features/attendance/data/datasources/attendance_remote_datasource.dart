import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_mark_model.dart';

class AttendanceRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'asistencias';

  
  Future<void> saveRecord(AttendanceMarkModel mark) async {
    final data = mark.toJson();
    
    data['timestamp'] = FieldValue.serverTimestamp();
    await _db.collection(_collection).add(data);
  }

  
  Future<AttendanceMarkModel?> getLastRecord(String userId) async {
    final querySnapshot = await _db
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null;
    }

    final doc = querySnapshot.docs.first;
    return AttendanceMarkModel.fromJson(doc.data(), doc.id);
  }

  
  
  Future<void> saveBatchRecords(List<AttendanceMarkModel> marks) async {
    if (marks.isEmpty) return;

    final batch = _db.batch();

    for (final mark in marks) {
      final docRef = _db.collection(_collection).doc();
      final data = mark.toJson();
      
      data['isSynchronized'] = true;
      data['timestamp'] = Timestamp.fromDate(mark.timestamp);
      batch.set(docRef, data);
    }

    await batch.commit();
  }
}
