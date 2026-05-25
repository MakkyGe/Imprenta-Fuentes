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
        // 🔥 CORREGIDO: Usamos el DTO para parsear de forma segura (incluyendo el Timestamp)
        // y lo transformamos a Entidad de Dominio con .toDomain()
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
      
      // 🔥 CORREGIDO: Convertimos la Entidad a DTO y luego a JSON (Map) 
      // para mantener la consistencia con el patrón del proyecto
      final dto = RolePermissionDto.fromDomain(permission);
      final dataToSave = dto.toJson();
      
      // Aseguramos que use el server timestamp de Firebase al actualizar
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
      return false; // Por seguridad, si falla, asumimos que no lo es o manejamos el error
    }
  }
}