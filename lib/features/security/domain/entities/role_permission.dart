class RolePermission {
  final String rol;        
  final String modulo;     
  
  final bool canCreate;
  final bool canRead;
  final bool canUpdate;
  final bool canDelete;

  RolePermission({
    required this.rol,
    required this.modulo,
    required this.canCreate,
    required this.canRead,
    required this.canUpdate,
    required this.canDelete,
  });

  /// Regla de Negocio del Dominio (Inciso b del RF14):
  /// Valida si el permiso actual viola las reglas de exclusión explícitas.
  bool hasSecurityConflict() {
    // 1. El rol "Operario" tiene bloqueado lectura y escritura en módulos sensibles
    if (rol == 'Operario') {
      final isSensitiveModule = modulo == 'Gestión de Personal' || 
                                modulo == 'Reportabilidad' || 
                                modulo == 'Administración/Facturas';
      
      if (isSensitiveModule && (canRead || canCreate || canUpdate || canDelete)) {
        return true; // Hay conflicto: un operario no puede tener estos accesos
      }
    }

    // 2. Ningún rol distinto a "Administrador" puede editar "Seguridad y Permisos"
    if (rol != 'Administrador' && modulo == 'Seguridad y Permisos') {
      if (canCreate || canUpdate || canDelete) {
        return true; // Hay conflicto: solo el Admin puede modificar seguridad
      }
    }

    return false; // El permiso es completamente válido y seguro
  }
}