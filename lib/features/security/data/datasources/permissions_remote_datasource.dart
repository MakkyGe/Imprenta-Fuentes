import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/role_permission.dart';
import 'package:imprenta_fuentes/features/auth/data/dtos/role_permission_dto.dart';class PermissionsRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<RolePermission>> getPermissionsByRole(String rol) async {
    try {
      final querySnapshot = await _firestore
          .collection('permissions')
          .where('rol', isEqualTo: rol)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        
        return RolePermissionDto.fromJson(data).toDomain();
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
      
      
      final dto = RolePermissionDto.fromDomain(permission);
      final dataToSave = dto.toJson();
      
      
      dataToSave['updatedAt'] = FieldValue.serverTimestamp();
      
      await _firestore.collection('permissions').doc(docId).set(
        dataToSave, 
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Error al actualizar permiso: $e');
    }
  }

  Future<bool> isLastGlobalAdmin(String rut) async {
    try {
      
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'Administrador')
          .get();

      if (querySnapshot.docs.length <= 1) {
        
        final lastAdmin = querySnapshot.docs.firstOrNull;
        if (lastAdmin != null && lastAdmin.data()['rut'] == rut) {
          return true;
        }
      }
      return false;
    } catch (e) {
      return false; 
    }
  }
}