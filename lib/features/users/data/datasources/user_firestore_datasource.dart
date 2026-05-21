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
    final snapshot = await _db
        .collection(_collection)
        .where('rut', isEqualTo: rut)
        .where('isDeleted', isEqualTo: false)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return _fromDoc(snapshot.docs.first);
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

  UserProfile _fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      rut: data['rut'] ?? '',
      nombre: data['nombre'] ?? '',
      correo: data['correo'] ?? '',
      cargo: data['cargo'] ?? '',
      rol: data['rol'] ?? '',
      isActive: data['isActive'] ?? true,
      isDeleted: data['isDeleted'] ?? false,
      fechaCreacion: data['fechaCreacion'] != null 
          ? (data['fechaCreacion'] as Timestamp).toDate() 
          : DateTime.now(),
      creadoPorUserId: data['creadoPorUserId'] ?? '',
      password: data['password'] ?? '',
    );
  }

  Map<String, dynamic> _toMap(UserProfile profile) => {
        'rut': profile.rut,
        'nombre': profile.nombre,
        'correo': profile.correo,
        'cargo': profile.cargo,
        'rol': profile.rol,
        'isActive': profile.isActive,
        'isDeleted': profile.isDeleted,
      };
  


}