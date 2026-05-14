import '../../domain/entities/role_permission.dart';
import '../../domain/repositories/permissions_repository.dart';
import '../datasources/permissions_remote_datasource.dart';

class PermissionsRepositoryImpl implements PermissionsRepository {
  final PermissionsRemoteDatasource _remoteDatasource;

  PermissionsRepositoryImpl(this._remoteDatasource);

  @override
  Future<List<RolePermission>> getPermissionsByRole(String rol) async {
    return await _remoteDatasource.getPermissionsByRole(rol);
  }

  @override
  Future<void> updateRolePermission(RolePermission permission) async {
    await _remoteDatasource.updatePermission(permission);
  }

  @override
  Future<bool> isLastGlobalAdmin(String rut) async {
    return await _remoteDatasource.isLastGlobalAdmin(rut);
  }
}
