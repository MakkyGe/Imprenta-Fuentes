import 'package:flutter/material.dart';
import '../../domain/entities/role_permission.dart';

class PermissionMatrixTable extends StatelessWidget {
  final List<RolePermission> permissions;
  final String selectedRole;
  final bool isSaving; // <-- NUEVO: Estado global de carga (Cargando)
  final void Function(String modulo, String action, bool value) onToggle;

  const PermissionMatrixTable({
    super.key,
    required this.permissions,
    required this.selectedRole,
    required this.onToggle,
    this.isSaving = false, // Por defecto no está cargando
  });

  static const _actions = ['Crear', 'Leer', 'Editar', 'Eliminar'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          _buildLegend(),
          const SizedBox(height: 10),
          ...permissions.map((permission) => _ModuleRow(
                permission: permission,
                role: selectedRole,
                actions: _actions,
                isSaving: isSaving, // <-- Propagación del estado
                onToggle: onToggle,
              )),
          const SizedBox(height: 8),
          _buildBlockedLegend(),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0056B3).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Expanded(
            flex: 5,
            child: Text(
              'Módulo',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0056B3),
                letterSpacing: 0.5,
              ),
            ),
          ),
          ..._actions.map(
            (a) => Expanded(
              flex: 2,
              child: Text(
                a,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0056B3),
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockedLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'Casillas grises = acceso bloqueado por regla de seguridad',
            style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  final RolePermission permission;
  final String role;
  final List<String> actions;
  final bool isSaving; // <-- NUEVO
  final void Function(String, String, bool) onToggle;

  const _ModuleRow({
    required this.permission,
    required this.role,
    required this.actions,
    required this.isSaving,
    required this.onToggle,
  });

  bool _getValue(String action) => switch (action) {
        'Crear' => permission.canCreate,
        'Leer' => permission.canRead,
        'Editar' => permission.canUpdate,
        'Eliminar' => permission.canDelete,
        _ => false,
      };

  IconData _getIcon(String modulo) => switch (modulo) {
        'Gestión de Usuarios' => Icons.manage_accounts_outlined,
        'Control de Producción' => Icons.precision_manufacturing_outlined,
        'Control de Asistencia' => Icons.access_time_outlined,
        'Inventario' => Icons.inventory_2_outlined,
        'Reportabilidad' => Icons.bar_chart_outlined,
        'Gestión de Personal' => Icons.badge_outlined,
        'Administración/Facturas' => Icons.receipt_long_outlined,
        'Seguridad y Permisos' => Icons.shield_outlined,
        'Comunicación' => Icons.forum_outlined,
        _ => Icons.extension_outlined,
      };

  @override
  Widget build(BuildContext context) {
    bool isActionBlocked(String action) {
      final testPermission = RolePermission(
        rol: permission.rol,
        modulo: permission.modulo,
        canCreate: action == 'Crear' ? true : permission.canCreate,
        canRead: action == 'Leer' ? true : permission.canRead,
        canUpdate: action == 'Editar' ? true : permission.canUpdate,
        canDelete: action == 'Eliminar' ? true : permission.canDelete,
      );
      return testPermission.hasSecurityConflict();
    }

    final anyBlocked = actions.any((a) => isActionBlocked(a));

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: anyBlocked ? const Color(0xFFE5E7EB) : const Color(0xFFF3F4F6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: anyBlocked
                        ? const Color(0xFFF3F4F6)
                        : const Color(0xFF0056B3).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getIcon(permission.modulo),
                    size: 17,
                    color: anyBlocked ? const Color(0xFFD1D5DB) : const Color(0xFF0056B3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    permission.modulo,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: anyBlocked ? const Color(0xFFD1D5DB) : const Color(0xFF1A1A2E),
                    ),
                  ),
                ),
                if (anyBlocked)
                  const Tooltip(
                    message: 'Acceso restringido por política de seguridad',
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 15,
                      color: Color(0xFFD1D5DB),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: actions.map((action) {
                final blocked = isActionBlocked(action);
                final currentValue = _getValue(action);

                return Expanded(
                  child: _ActionCell(
                    action: action,
                    value: blocked ? false : currentValue,
                    isBlocked: blocked,
                    isLoading: isSaving, // <-- Asignación de estado
                    onChanged: (blocked || isSaving) 
                        ? null 
                        : (val) => onToggle(permission.modulo, action, val),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCell extends StatelessWidget {
  final String action;
  final bool value;
  final bool isBlocked;
  final bool isLoading; // <-- NUEVO
  final ValueChanged<bool>? onChanged;

  const _ActionCell({
    required this.action,
    required this.value,
    required this.isBlocked,
    required this.isLoading,
    required this.onChanged,
  });

  Color get _activeColor => switch (action) {
        'Crear' => const Color(0xFF0056B3),
        'Leer' => const Color(0xFF059669),
        'Editar' => const Color(0xFF7C3AED),
        'Eliminar' => const Color(0xFFD32F2F),
        _ => const Color(0xFF0056B3),
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ESTADOS DE JIRA: Manejo del elemento visual interactivo
        SizedBox(
          height: 38, // Mantiene la misma altura para evitar saltos bruscos en la UI
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(_activeColor),
                    ),
                  )
                : Transform.scale(
                    scale: 0.78,
                    child: Switch(
                      value: isBlocked ? false : value,
                      onChanged: onChanged, // Inactivo si es null (bloqueado o guardando)
                      activeThumbColor: Colors.white,
                      activeTrackColor: _activeColor,
                      inactiveThumbColor: isBlocked ? const Color(0xFFE5E7EB) : const Color(0xFFD1D5DB),
                      inactiveTrackColor: isBlocked ? const Color(0xFFF3F4F6) : const Color(0xFFE5E7EB),
                      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                        if (isBlocked) return const Color(0xFFE5E7EB);
                        return Colors.transparent;
                      }),
                    ),
                  ),
          ),
        ),
        Text(
          action,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isBlocked 
                ? const Color(0xFFD1D5DB) 
                : (value && !isLoading ? _activeColor : const Color(0xFF9CA3AF)),
          ),
        ),
      ],
    );
  }
}