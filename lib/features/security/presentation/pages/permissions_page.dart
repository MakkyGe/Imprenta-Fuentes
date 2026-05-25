import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/permission_matrix_table.dart';
import '../widgets/security_confirmation_modal.dart';
import '../viewmodels/permissions_viewmodel.dart';

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // 🔥 CONFIGURACIÓN ADICIONAL DE INTEGRACIÓN:
    // Gatilla la consulta remota a Firestore inmediatamente después de montar la pantalla.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Nota: Asegúrate de que el método de carga en tu permissions_viewmodel.dart 
      // coincida exactamente con este nombre (loadPermissions).
      context.read<PermissionsViewModel>().loadPermissions();
    });
  }

  Future<void> _onSavePressed(PermissionsViewModel viewModel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SecurityConfirmationModal(
        roleName: viewModel.selectedRole.toUpperCase(),
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSaving = true);
    try {
      await viewModel.savePermissions();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFD32F2F),
          content: Text('Error al guardar: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PermissionsViewModel>();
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
            child: Icon(Icons.shield_outlined, color: colors.primary, size: 26),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: viewModel.isLoading
          ? const _LoadingIndicator()
          : Column(
              children: [
                _RoleSelector(
                  selectedRole: viewModel.selectedRole,
                  availableRoles: viewModel.availableRoles,
                  onRoleChanged: _isSaving ? (_) {} : viewModel.changeRole,
                ),
                Expanded(
                  child: PermissionMatrixTable(
                    permissions: viewModel.permissions,
                    selectedRole: viewModel.selectedRole,
                    isSaving: _isSaving,
                    onToggle: viewModel.togglePermission,
                  ),
                ),
                _SaveBar(
                  isSaving: _isSaving,
                  onSave: () => _onSavePressed(viewModel),
                ),
              ],
            ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  final String selectedRole;
  final List<String> availableRoles;
  final ValueChanged<String> onRoleChanged;

  const _RoleSelector({
    required this.selectedRole,
    required this.availableRoles,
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
            children: availableRoles.map((role) {
              final isSelected = role == selectedRole;
              final color = _roleColor(role);
              return Expanded(
                child: GestureDetector(
                  onTap: () => onRoleChanged(role),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(right: role != availableRoles.last ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withValues(alpha: 0.12) : const Color(0xFFF3F4F6),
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
                          role,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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

  Color _roleColor(String role) => switch (role) {
        'Administrador' => const Color(0xFF0056B3),
        'Jefe' => const Color(0xFF7C3AED),
        'Operario' => const Color(0xFF059669),
        _ => const Color(0xFF6B7280),
      };

  IconData _roleIcon(String role) => switch (role) {
        'Administrador' => Icons.admin_panel_settings_outlined,
        'Jefe' => Icons.supervisor_account_outlined,
        'Operario' => Icons.engineering_outlined,
        _ => Icons.person_outline,
      };
}

class _SaveBar extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onSave;

  const _SaveBar({required this.isSaving, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.save_outlined, size: 20),
          label: Text(
            isSaving ? 'Guardando...' : 'Guardar Cambios',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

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