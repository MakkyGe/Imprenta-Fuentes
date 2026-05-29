import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/users_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/user_form_page.dart'; 

class GestionUsuariosPage extends StatefulWidget {
  final String adminRut;

  const GestionUsuariosPage({super.key, required this.adminRut});

  @override
  State<GestionUsuariosPage> createState() => _GestionUsuariosPageState();
}

class _GestionUsuariosPageState extends State<GestionUsuariosPage> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UsersViewModel>(context, listen: false).loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final usersViewModel = context.watch<UsersViewModel>();
    final colors = Theme.of(context).colorScheme;
    
    // Filtrar localmente por RUT o por Nombre
    final filteredUsers = usersViewModel.users.where((user) {
      final query = _searchQuery.toLowerCase();
      return user.nombre.toLowerCase().contains(query) ||
             user.rut.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            Navigator.pop(context); 
          },
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gestión de Usuarios',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            Text(
              'Administrar, editar y dar de baja perfiles',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.people_alt_outlined, color: colors.primary, size: 26),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: usersViewModel.isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF0056B3)),
                  SizedBox(height: 16),
                  Text(
                    'Cargando lista de usuarios...',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Buscar por RUT o Nombre...',
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF)),
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredUsers.isEmpty
                      ? const Center(
                          child: Text(
                            'No se encontraron usuarios.',
                            style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];
                            final esElMismoAdmin = user.rut == widget.adminRut;
                            final initial = user.nombre.trim().isNotEmpty ? user.nombre.trim()[0].toUpperCase() : '?';

                            final roleColor = _roleColor(user.rol);

                            return Card(
                              color: Colors.white,
                              elevation: 0,
                              margin: const EdgeInsets.only(bottom: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: const BorderSide(color: Color(0xFFE5E7EB)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 24,
                                          backgroundColor: roleColor.withValues(alpha: 0.1),
                                          child: Text(
                                            initial,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: roleColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                user.nombre,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 15,
                                                  color: Color(0xFF1A1A2E),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'RUT: ${user.rut}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF6B7280),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: user.isActive 
                                                ? const Color(0xFFE8F5E9) 
                                                : const Color(0xFFFFEBEE),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                size: 8,
                                                color: user.isActive ? Colors.green : Colors.red,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                user.isActive ? 'Activo' : 'Inactivo',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: user.isActive 
                                                      ? const Color(0xFF2E7D32) 
                                                      : const Color(0xFFC62828),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 20, color: Color(0xFFE5E7EB)),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _buildDetailRow(
                                            icon: Icons.work_outline_rounded,
                                            label: 'CARGO',
                                            value: user.cargo,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildDetailRow(
                                            icon: Icons.admin_panel_settings_outlined,
                                            label: 'ROL EN EL SISTEMA',
                                            value: user.rol,
                                            valueColor: roleColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    if (!esElMismoAdmin) ...[
                                      const Divider(height: 24, color: Color(0xFFE5E7EB)),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () async {
                                              await Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => UserFormPage(
                                                    user: user,
                                                    adminRut: widget.adminRut,
                                                  ),
                                                ),
                                              );
                                              if (context.mounted) {
                                                context.read<UsersViewModel>().loadUsers();
                                              }
                                            },
                                            icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF0056B3)),
                                            label: const Text('Editar', style: TextStyle(color: Color(0xFF0056B3), fontWeight: FontWeight.w600, fontSize: 13)),
                                            style: TextButton.styleFrom(
                                              backgroundColor: const Color(0xFFEAF2FD),
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton.icon(
                                            onPressed: () => _confirmDelete(user),
                                            icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFD32F2F)),
                                            label: const Text('Eliminar', style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.w600, fontSize: 13)),
                                            style: TextButton.styleFrom(
                                              backgroundColor: const Color(0xFFFCE8E6),
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UserFormPage(adminRut: widget.adminRut),
            ),
          );
          if (context.mounted) {
            context.read<UsersViewModel>().loadUsers();
          }
        },
        backgroundColor: const Color(0xFF0056B3),
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Nuevo Trabajador', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Color _roleColor(String role) => switch (role) {
        'Administrador' => const Color(0xFF0056B3),
        'Jefe' => const Color(0xFF7C3AED),
        'Operario' => const Color(0xFF059669),
        _ => const Color(0xFF6B7280),
      };



  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF9CA3AF), size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF9CA3AF),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? const Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmDelete(UserProfile user) {
    final vm = context.read<UsersViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F)),
            SizedBox(width: 10),
            Text('¿Eliminar Usuario?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Text(
          '¿Estás seguro de que deseas realizar la eliminación lógica del perfil de ${user.nombre}? Sus registros históricos no se verán afectados.',
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'CANCELAR',
              style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final err = await vm.deleteUser(user.rut, widget.adminRut);
              
              if (!context.mounted) return;

              if (err != null) {
                _showSafeSnackBar(messenger, err, isError: true);
              } else {
                _showSafeSnackBar(messenger, 'Usuario eliminado de forma lógica.', isError: false);
              }
            },
            child: const Text('ELIMINAR', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showSafeSnackBar(ScaffoldMessengerState messenger, String msg, {required bool isError}) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}