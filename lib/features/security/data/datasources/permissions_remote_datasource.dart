import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/role_permission.dart';

class PermissionsRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<RolePermission>> getPermissionsByRole(String rol) async {
    try {
      final querySnapshot = await _firestore
          .collection('permissions')
          .where('rol', isEqualTo: rol)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return RolePermission(
          rol: data['rol'] ?? '',
          modulo: data['modulo'] ?? '',
          canCreate: data['canCreate'] ?? false,
          canRead: data['canRead'] ?? false,
          canUpdate: data['canUpdate'] ?? false,
          canDelete: data['canDelete'] ?? false,
        );
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener permisos: $e');
    }
  }

  Future<void> updatePermission(RolePermission permission) async {
    try {
      final docId = '${permission.rol}_${permission.modulo}'
          .replaceAll(' ', '_')
          .replaceAll('/', '_')
          .toLowerCase();
      
      await _firestore.collection('permissions').doc(docId).set({
        'rol': permission.rol,
        'modulo': permission.modulo,
        'canCreate': permission.canCreate,
        'canRead': permission.canRead,
        'canUpdate': permission.canUpdate,
        'canDelete': permission.canDelete,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Error al actualizar permiso: $e');
    }
  }

  Future<bool> isLastGlobalAdmin(String rut) async {
    try {
      // Buscamos todos los usuarios con rol Administrador
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'Administrador')
          .get();

      if (querySnapshot.docs.length <= 1) {
        // Si hay 1 o menos, y ese usuario es el que estamos consultando, es el último
        final lastAdmin = querySnapshot.docs.firstOrNull;
        if (lastAdmin != null && lastAdmin.data()['rut'] == rut) {
          return true;
        }
      }
      return false;
    } catch (e) {
      return false; // Por seguridad, si falla, asumimos que no es el último o manejamos el error
    }
  }
}
