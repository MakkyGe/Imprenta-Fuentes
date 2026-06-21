import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_mark_model.dart';

class AttendanceRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'asistencias';

  Future<void> saveRecord(AttendanceMarkModel mark) async {
    final data = mark.toJson();
    data['timestamp'] = FieldValue.serverTimestamp();
    
    if (mark.id.isNotEmpty && !mark.id.contains(RegExp(r'^[0-9]+$'))) {
      await _db.collection(_collection).doc(mark.id).set(data);
    } else {
      await _db.collection(_collection).add(data);
    }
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
    final data = doc.data();
    
    if (data['timestamp'] == null) {
      data['timestamp'] = Timestamp.fromDate(DateTime.now().toUtc());
    }

    final markTimestamp = data['timestamp'] as Timestamp;

    final userDoc = await _db.collection('usuarios').doc(userId).get();
    if (userDoc.exists) {
      final userData = userDoc.data();
      if (userData != null && userData['fechaCreacion'] != null) {
        Timestamp? userCreatedTimestamp;
        if (userData['fechaCreacion'] is Timestamp) {
          userCreatedTimestamp = userData['fechaCreacion'] as Timestamp;
        } else if (userData['fechaCreacion'] is String) {
          final parsed = DateTime.tryParse(userData['fechaCreacion']);
          if (parsed != null) {
            userCreatedTimestamp = Timestamp.fromDate(parsed);
          }
        }

        if (userCreatedTimestamp != null && markTimestamp.compareTo(userCreatedTimestamp) < 0) {
          return null;
        }
      }
    }

    return AttendanceMarkModel.fromJson(data, doc.id);
  }

  Future<List<AttendanceMarkModel>> getStaffRecords() async {
    final querySnapshot = await _db
        .collection(_collection)
        .orderBy('timestamp', descending: true)
        .get();

    return querySnapshot.docs.map((doc) {
      final data = doc.data();
      if (data['timestamp'] == null) {
        data['timestamp'] = Timestamp.fromDate(DateTime.now().toUtc());
      }
      return AttendanceMarkModel.fromJson(data, doc.id);
    }).toList();
  }

  Future<void> saveBatchRecords(List<AttendanceMarkModel> marks) async {
    if (marks.isEmpty) return;

    final batch = _db.batch();

    for (final mark in marks) {
      final docRef = _db.collection(_collection).doc();
      final data = mark.toJson();
      
      data['isSynchronized'] = true;
      data['timestamp'] = FieldValue.serverTimestamp();
      batch.set(docRef, data);
    }

    await batch.commit();
  }
}