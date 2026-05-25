import 'package:flutter/material.dart';
import '../../domain/entities/role_permission.dart';
import '../../domain/usecases/get_permissions_by_role_usecase.dart';
import '../../domain/usecases/update_role_permission_usecase.dart';

class PermissionsViewModel extends ChangeNotifier {
  final GetPermissionsByRoleUseCase _getPermissionsUseCase;
  final UpdateRolePermissionUseCase _updatePermissionUseCase;

  bool _isLoading = true;
  String _selectedRole = 'Jefe';
  List<RolePermission> _permissions = [];

  PermissionsViewModel(this._getPermissionsUseCase, this._updatePermissionUseCase) {
    _loadPermissions();
  }
  



  bool get isLoading => _isLoading;
  String get selectedRole => _selectedRole;
  List<RolePermission> get permissions => _permissions;

  // Lista de roles disponibles (estandarizados con el dominio)
  final List<String> availableRoles = ['Administrador', 'Jefe', 'Operario'];

  // Lista de módulos (estandarizados con el dominio de Luciano)
  final List<String> availableModules = [
    'Gestión de Usuarios',
    'Control de Producción',
    'Control de Asistencia',
    'Inventario',
    'Reportabilidad',
    'Gestión de Personal',
    'Administración/Facturas',
    'Seguridad y Permisos',
    'Comunicación',
  ];

  Future<void> loadPermissions() async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _getPermissionsUseCase.execute(_selectedRole);
      
      // Si el rol no tiene permisos configurados en DB, creamos una lista base
      if (result.isEmpty) {
        _permissions = availableModules.map((modulo) {
          return RolePermission(
            rol: _selectedRole,
            modulo: modulo,
            canCreate: false,
            canRead: true, // Por defecto lectura habilitada
            canUpdate: false,
            canDelete: false,
          );
        }).toList();
      } else {
        _permissions = result;
      }
    } catch (e) {
      debugPrint('Error loading permissions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void changeRole(String role) {
    if (_selectedRole == role) return;
    _selectedRole = role;
    loadPermissions();
  }

  void togglePermission(String modulo, String action, bool value) {
    final index = _permissions.indexWhere((p) => p.modulo == modulo);
    if (index == -1) return;

    final current = _permissions[index];
    
    // Creamos una nueva instancia para validar conflicto
    final updated = RolePermission(
      rol: current.rol,
      modulo: current.modulo,
      canCreate: action == 'Crear' ? value : current.canCreate,
      canRead: action == 'Leer' ? value : current.canRead,
      canUpdate: action == 'Editar' ? value : current.canUpdate,
      canDelete: action == 'Eliminar' ? value : current.canDelete,
    );

    // Validar Regla de Negocio del Dominio (RF14)
    if (updated.hasSecurityConflict()) {
      // No permitimos el cambio si hay conflicto
      return;
    }

    _permissions[index] = updated;
    notifyListeners();
  }

  Future<void> savePermissions() async {
    try {
      for (final permission in _permissions) {
        await _updatePermissionUseCase.execute(permission);
      }
    } catch (e) {
      debugPrint('Error saving permissions: $e');
      rethrow;
    }
  }
}
