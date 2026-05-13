import 'package:flutter/material.dart';
// Importa desde la página principal donde viven los modelos y hasSecurityConflict.
// Ajusta la ruta al alias de tu proyecto si usas barrel exports.
import '../pages/permissions_page.dart';

/// Tabla/listado que cruza [módulos] (filas) con las acciones CRUD (columnas).
///
/// Responsabilidades:
/// - Renderizar el estado actual de cada permiso como un [Switch].
/// - Usar [hasSecurityConflict] para deshabilitar y pintar de gris las
///   celdas bloqueadas según el rol seleccionado (inciso b del RF14).
/// - Delegar el cambio de valor al callback [onToggle] sin modificar estado
///   local (el estado vive en [PermissionsViewModel]).
class PermissionMatrixTable extends StatelessWidget {
  final Map<AppModule, ModulePermission> permissions;
  final AppRole selectedRole;
  final void Function(AppModule module, String action, bool value) onToggle;

  const PermissionMatrixTable({
    super.key,
    required this.permissions,
    required this.selectedRole,
    required this.onToggle,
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
        ...AppModule.values.map((module) => _ModuleRow(
              module: module,
              permission: permissions[module]!,
              role: selectedRole,
              actions: _actions,
              onToggle: onToggle,
            )),
        const SizedBox(height: 8),
        _buildBlockedLegend(),
      ],

      ),
      
    );
  }

  // leyenda de acciones en la cabecera
  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0056B3).withOpacity(0.06),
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

// ---------------------------------------------------------------------------
// Fila por módulo
// ---------------------------------------------------------------------------

class _ModuleRow extends StatelessWidget {
  final AppModule module;
  final ModulePermission permission;
  final AppRole role;
  final List<String> actions;
  final void Function(AppModule, String, bool) onToggle;

  const _ModuleRow({
    required this.module,
    required this.permission,
    required this.role,
    required this.actions,
    required this.onToggle,
  });

  bool _getValue(String action) => switch (action) {
        'Crear' => permission.crear,
        'Leer' => permission.leer,
        'Editar' => permission.editar,
        'Eliminar' => permission.eliminar,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final anyBlocked = actions.any((a) => hasSecurityConflict(role, module, a));

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: anyBlocked
              ? const Color(0xFFE5E7EB)
              : const Color(0xFFF3F4F6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera del módulo
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: anyBlocked
                        ? const Color(0xFFF3F4F6)
                        : const Color(0xFF0056B3).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    module.icon,
                    size: 17,
                    color: anyBlocked
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF0056B3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    module.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: anyBlocked
                          ? const Color(0xFFD1D5DB)
                          : const Color(0xFF1A1A2E),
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
          // Fila de switches
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: actions.map((action) {
                final blocked = hasSecurityConflict(role, module, action);
                final currentValue = _getValue(action);

                return Expanded(
                  child: _ActionCell(
                    action: action,
                    value: blocked ? false : currentValue,
                    isBlocked: blocked,
                    onChanged: blocked
                        ? null
                        : (val) => onToggle(module, action, val),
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

// ---------------------------------------------------------------------------
// Celda individual con switch
// ---------------------------------------------------------------------------

class _ActionCell extends StatelessWidget {
  final String action;
  final bool value;
  final bool isBlocked;
  final ValueChanged<bool>? onChanged;

  const _ActionCell({
    required this.action,
    required this.value,
    required this.isBlocked,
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
        // Switch con estilo bloqueado en gris cuando corresponde
        Transform.scale(
          scale: 0.78,
          child: Switch(
            value: isBlocked ? false : value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: _activeColor,
            inactiveThumbColor: isBlocked
                ? const Color(0xFFE5E7EB)
                : const Color(0xFFD1D5DB),
            inactiveTrackColor: isBlocked
                ? const Color(0xFFF3F4F6)  // gris claro = bloqueado
                : const Color(0xFFE5E7EB),
            trackOutlineColor: WidgetStateProperty.resolveWith((states) {
              if (isBlocked) return const Color(0xFFE5E7EB);
              return Colors.transparent;
            }),
          ),
        ),
        Text(
          action,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isBlocked
                ? const Color(0xFFD1D5DB)   // texto gris = bloqueado
                : (value ? _activeColor : const Color(0xFF9CA3AF)),
          ),
        ),
      ],
    );
  }
}