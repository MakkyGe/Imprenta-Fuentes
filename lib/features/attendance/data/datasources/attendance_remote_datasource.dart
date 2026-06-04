import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_mark_model.dart';

class AttendanceRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'asistencias';

  /// Guarda un registro de asistencia en Firestore usando la hora del servidor.
  Future<void> saveRecord(AttendanceMarkModel mark) async {
    final data = mark.toJson();
    // Reemplazamos la fecha local con la del servidor para cumplir con la Regla A de Asistencia
    data['timestamp'] = FieldValue.serverTimestamp();
    await _db.collection(_collection).add(data);
  }

  /// Consulta el último registro de asistencia de un usuario en Firestore.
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

  /// Guarda un conjunto de marcas pendientes acumuladas sin conexión mediante un WriteBatch.
  /// Preserva la fecha en la que se realizaron localmente para evitar alterar las marcas retroactivamente.
  Future<void> saveBatchRecords(List<AttendanceMarkModel> marks) async {
    if (marks.isEmpty) return;

    final batch = _db.batch();

    for (final mark in marks) {
      final docRef = _db.collection(_collection).doc();
      final data = mark.toJson();
      // Nos aseguramos de forzar que esté marcado como sincronizado
      data['isSynchronized'] = true;
      // Mantenemos el timestamp original en el que el operario marcó offline
      data['timestamp'] = Timestamp.fromDate(mark.timestamp);
      batch.set(docRef, data);
    }

    await batch.commit();
  }
}
