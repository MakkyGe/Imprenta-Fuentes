import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart'; 

class AuditFirestoreDatasource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _collection = 'audit_logs';
  
  
  final Logger _logger = Logger();

  Future<void> registrarAccionCritica({
    required String targetRut,
    required String targetNombre,
    required String accion,
    required String detalle,
  }) async {
    try {
      
      final adminUser = _auth.currentUser;
      if (adminUser == null) return; 

      
      await _db.collection(_collection).add({
        'admin_uid': adminUser.uid,
        'admin_correo': adminUser.email ?? 'Sin correo',
        'target_rut': targetRut,
        'target_nombre': targetNombre,
        'accion': accion,
        'detalle': detalle,
        'timestamp': FieldValue.serverTimestamp(), 
      });
      
      
      _logger.i('✅ [Auditoría] Registro exitoso: $accion sobre $targetRut');
      
    } catch (e) {
      
      _logger.e('⚠️ [Auditoría] Error al guardar registro: $e');
    }
  }
}