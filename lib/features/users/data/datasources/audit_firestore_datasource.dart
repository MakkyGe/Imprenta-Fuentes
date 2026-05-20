import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuditFirestoreDatasource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _collection = 'audit_logs';

  Future<void> registrarAccionCritica({
    required String targetRut,
    required String targetNombre,
    required String accion,
    required String detalle,
  }) async {
    try {
      // 1. Identificamos al administrador en sesión
      final adminUser = _auth.currentUser;
      if (adminUser == null) return; 

      // 2. Insertamos el documento inmutable en Firestore
      await _db.collection(_collection).add({
        'admin_uid': adminUser.uid,
        'admin_correo': adminUser.email ?? 'Sin correo',
        'target_rut': targetRut,
        'target_nombre': targetNombre,
        'accion': accion,
        'detalle': detalle,
        'timestamp': FieldValue.serverTimestamp(), 
      });
      
      print('✅ [Auditoría] Registro exitoso: $accion sobre $targetRut');
      
    } catch (e) {
      
      print('⚠️ [Auditoría] Error al guardar registro: $e');
    }
  }
}