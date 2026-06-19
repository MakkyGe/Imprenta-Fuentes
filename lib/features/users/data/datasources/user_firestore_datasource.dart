import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_profile.dart';

class UserFirestoreDatasource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'usuarios';

  Future<List<UserProfile>> getAllProfiles() async {
    final snapshot = await _db
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => _fromDoc(doc)).toList();
  }

  Future<UserProfile?> getProfileByRut(String rut) async {
    final doc = await _db.collection(_collection).doc(rut).get();
    if (!doc.exists) return null;
    final data = doc.data() as Map<String, dynamic>;
    if (data['isDeleted'] == true) return null;
    return _fromDoc(doc);
  }

  Future<UserProfile?> getProfileByEmail(String email) async {
    final query = await _db
        .collection(_collection)
        .where('correo', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    final doc = query.docs.first;
    final data = doc.data();
    if (data['isDeleted'] == true) return null;
    return _fromDoc(doc);
  }

  Future<bool> profileExists(String rut) async {
    final doc = await _db.collection(_collection).doc(rut).get();
    return doc.exists;
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _db.collection(_collection).doc(profile.rut).set(_toMap(profile));
  }

  Future<void> deleteProfile(String rut) async {
    await _db.collection(_collection).doc(rut).update({
      'isActive': false,
      'isDeleted': true,
    });
  }

  Future<int> getActiveAdminsCount() async {
    final snapshot = await _db.collection(_collection)
        .where('rol', isEqualTo: 'Administrador')
        .where('isActive', isEqualTo: true)
        .where('isDeleted', isEqualTo: false)
        .get();
        
    return snapshot.docs.length; 
  }

  Future<void> updateUserAvailability(String rut, bool isAvailable) async {
    await _db.collection(_collection).doc(rut).update({
      'isAvailable': isAvailable,
    });
  }

  UserProfile _fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    DateTime fechaValida = DateTime.now();
    if (data['fechaCreacion'] != null) {
      if (data['fechaCreacion'] is Timestamp) {
        fechaValida = (data['fechaCreacion'] as Timestamp).toDate();
      } else if (data['fechaCreacion'] is String) {
        fechaValida = DateTime.tryParse(data['fechaCreacion']) ?? DateTime.now();
      }
    }

    return UserProfile(
      id: data['id'],
      rut: data['rut'] ?? doc.id, 
      nombre: data['nombre'] ?? 'Sin Nombre',
      correo: data['correo'] ?? '',
      cargo: data['cargo'] ?? '',
      rol: data['rol'] ?? '',
      sueldoBase: (data['sueldoBase'] as num?)?.toDouble() ?? 0.0,
      isActive: data['isActive'] ?? true,
      isDeleted: data['isDeleted'] ?? false,
      fechaCreacion: fechaValida,
      creadoPorUserId: data['creadoPorUserId'] ?? '',
      password: data['password'] ?? '',
    );
  }

  Map<String, dynamic> _toMap(UserProfile profile) => {
        'id': profile.id,
        'rut': profile.rut,
        'nombre': profile.nombre,
        'correo': profile.correo,
        'cargo': profile.cargo,
        'rol': profile.rol,
        'sueldoBase': profile.sueldoBase,
        'isActive': profile.isActive,
        'isDeleted': profile.isDeleted,
        'isAvailable': true,
        'password': profile.password,
        'creadoPorUserId': profile.creadoPorUserId,
        'fechaCreacion': Timestamp.fromDate(profile.fechaCreacion), 
      };
}