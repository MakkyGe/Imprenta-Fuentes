import 'package:flutter/material.dart';
import '../widgets/permission_matrix_table.dart';
import '../widgets/security_confirmation_modal.dart';

// ---------------------------------------------------------------------------
// Modelo liviano de permisos (en un proyecto real vendría del dominio/data)
// ---------------------------------------------------------------------------

enum AppRole { administrador, jefe, operario }

enum AppModule {
  gestionUsuarios,
  controlProduccion,
  controlAsistencia,
  inventario,
  reportabilidad,
  gestionPersonal,
  administracionFacturas,
  seguridadPermisos,
  comunicacion,
}

extension AppModuleLabel on AppModule {
  String get label => switch (this) {
        AppModule.gestionUsuarios => 'Gestión de Usuarios',
        AppModule.controlProduccion => 'Control de Producción',
        AppModule.controlAsistencia => 'Control de Asistencia',
        AppModule.inventario => 'Inventario',
        AppModule.reportabilidad => 'Reportabilidad',
        AppModule.gestionPersonal => 'Gestión de Personal (Sueldos)',
        AppModule.administracionFacturas => 'Administración / Facturas',
        AppModule.seguridadPermisos => 'Seguridad y Permisos',
        AppModule.comunicacion => 'Comunicación',
      };

  IconData get icon => switch (this) {
        AppModule.gestionUsuarios => Icons.manage_accounts_outlined,
        AppModule.controlProduccion => Icons.precision_manufacturing_outlined,
        AppModule.controlAsistencia => Icons.access_time_outlined,
        AppModule.inventario => Icons.inventory_2_outlined,
        AppModule.reportabilidad => Icons.bar_chart_outlined,
        AppModule.gestionPersonal => Icons.badge_outlined,
        AppModule.administracionFacturas => Icons.receipt_long_outlined,
        AppModule.seguridadPermisos => Icons.shield_outlined,
        AppModule.comunicacion => Icons.forum_outlined,
      };
}

/// Reglas de exclusión del RF14 adaptadas a 3 roles.
/// Devuelve true si la combinación [role, module, action] está bloqueada.
bool hasSecurityConflict(AppRole role, AppModule module, String action) {
  // Operario: sin acceso (lectura ni escritura) a Gestión de Personal,
  // Reportabilidad ni Administración/Facturas.
  if (role == AppRole.operario) {
    const blocked = {
      AppModule.gestionPersonal,
      AppModule.reportabilidad,
      AppModule.administracionFacturas,
    };
    if (blocked.contains(module)) return true;
  }

  // Solo Administrador puede editar/crear/eliminar en Seguridad y Permisos.
  if (module == AppModule.seguridadPermisos && role != AppRole.administrador) {
    if (action != 'Leer') return true;
  }

  return false;
}

// ---------------------------------------------------------------------------
// Estado de permiso por módulo
// ---------------------------------------------------------------------------

class ModulePermission {
  final AppModule module;
  bool crear;
  bool leer;
  bool editar;
  bool eliminar;

  ModulePermission({
    required this.module,
    this.crear = false,
    this.leer = false,
    this.editar = false,
    this.eliminar = false,
  });

  ModulePermission copyWith({
    bool? crear,
    bool? leer,
    bool? editar,
    bool? eliminar,
  }) =>
      ModulePermission(
        module: module,
        crear: crear ?? this.crear,
        leer: leer ?? this.leer,
        editar: editar ?? this.editar,
        eliminar: eliminar ?? this.eliminar,
      );
}

// ---------------------------------------------------------------------------
// ViewModel simulado (en el proyecto real se conecta al dominio via Provider/
// Riverpod/BLoC según lo que elija el Tech Lead)
// ---------------------------------------------------------------------------

class PermissionsViewModel extends ChangeNotifier {
  bool isLoading = true;
  AppRole selectedRole = AppRole.jefe;
  late Map<AppModule, ModulePermission> _permissions;

  PermissionsViewModel() {
    _loadPermissions();
  }

  Map<AppModule, ModulePermission> get permissions => _permissions;

  Future<void> _loadPermissions() async {
    // Simula latencia de red
    await Future.delayed(const Duration(milliseconds: 800));
    _permissions = {
      for (final m in AppModule.values)
        m: ModulePermission(module: m, leer: true),
    };
    isLoading = false;
    notifyListeners();
  }

  void changeRole(AppRole role) {
    selectedRole = role;
    notifyListeners();
  }

  void togglePermission(AppModule module, String action, bool value) {
    if (hasSecurityConflict(selectedRole, module, action)) return;

    final current = _permissions[module]!;
    _permissions[module] = switch (action) {
      'Crear' => current.copyWith(crear: value),
      'Leer' => current.copyWith(leer: value),
      'Editar' => current.copyWith(editar: value),
      'Eliminar' => current.copyWith(eliminar: value),
      _ => current,
    };
    notifyListeners();
  }

  /// Simula el guardado en servidor
  Future<void> savePermissions() async {
    await Future.delayed(const Duration(milliseconds: 600));
    // Aquí iría: permissionsRepository.updateRolePermissions(selectedRole, _permissions)
  }
}

// ---------------------------------------------------------------------------
// PermissionsPage
// ---------------------------------------------------------------------------

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  final PermissionsViewModel _viewModel = PermissionsViewModel();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Flujo de guardado con modal de confirmación obligatorio (RNF11)
  // -------------------------------------------------------------------------
  Future<void> _onSavePressed() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SecurityConfirmationModal(
        roleName: _viewModel.selectedRole.name.toUpperCase(),
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSaving = true);
    try {
      await _viewModel.savePermissions();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'Permisos actualizados correctamente',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // -------------------------------------------------------------------------
  // UI
  // -------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seguridad y Permisos',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            Text(
              'Configuración de accesos por rol',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.shield_outlined,
                color: colors.primary, size: 26),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: _viewModel.isLoading
          ? const _LoadingIndicator()
          : Column(
              children: [
                _RoleSelector(
                  selectedRole: _viewModel.selectedRole,
                  onRoleChanged: _viewModel.changeRole,
                ),
                Expanded(
                  child: PermissionMatrixTable(
                    permissions: _viewModel.permissions,
                    selectedRole: _viewModel.selectedRole,
                    onToggle: _viewModel.togglePermission,
                  ),
                ),
                _SaveBar(
                  isSaving: _isSaving,
                  onSave: _onSavePressed,
                ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget selector de rol
// ---------------------------------------------------------------------------

class _RoleSelector extends StatelessWidget {
  final AppRole selectedRole;
  final ValueChanged<AppRole> onRoleChanged;

  const _RoleSelector({
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Seleccionar rol',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: AppRole.values.map((role) {
              final isSelected = role == selectedRole;
              final color = _roleColor(role);
              return Expanded(
                child: GestureDetector(
                  onTap: () => onRoleChanged(role),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(
                        right: role != AppRole.operario ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withOpacity(0.12) : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? color : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _roleIcon(role),
                          size: 20,
                          color: isSelected ? color : const Color(0xFF9CA3AF),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _roleLabel(role),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected ? color : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _roleColor(AppRole role) => switch (role) {
        AppRole.administrador => const Color(0xFF0056B3),
        AppRole.jefe => const Color(0xFF7C3AED),
        AppRole.operario => const Color(0xFF059669),
      };

  IconData _roleIcon(AppRole role) => switch (role) {
        AppRole.administrador => Icons.admin_panel_settings_outlined,
        AppRole.jefe => Icons.supervisor_account_outlined,
        AppRole.operario => Icons.engineering_outlined,
      };

  String _roleLabel(AppRole role) => switch (role) {
        AppRole.administrador => 'Administrador',
        AppRole.jefe => 'Jefe',
        AppRole.operario => 'Operario',
      };
}

// ---------------------------------------------------------------------------
// Barra inferior de guardado
// ---------------------------------------------------------------------------

class _SaveBar extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onSave;

  const _SaveBar({required this.isSaving, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton.icon(
          onPressed: isSaving ? null : onSave,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0056B3),
            disabledBackgroundColor: const Color(0xFF9CA3AF),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.save_outlined, size: 20),
          label: Text(
            isSaving ? 'Guardando...' : 'Guardar Cambios',
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Indicador de carga
// ---------------------------------------------------------------------------

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Color(0xFF0056B3)),
          SizedBox(height: 16),
          Text(
            'Cargando matriz de permisos...',
            style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
        ],
      ),
    );
  }
}