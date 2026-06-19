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

  
  bool hasSecurityConflict() {
    
    if (rol == 'Operario') {
      final isSensitiveModule = modulo == 'Gestión de Personal' || 
                                modulo == 'Reportabilidad' || 
                                modulo == 'Administración/Facturas';
      
      if (isSensitiveModule && (canRead || canCreate || canUpdate || canDelete)) {
        return true; 
      }
    }

    
    if (rol != 'Administrador' && modulo == 'Seguridad y Permisos') {
      if (canCreate || canUpdate || canDelete) {
        return true; 
      }
    }

    return false; 
  }
}