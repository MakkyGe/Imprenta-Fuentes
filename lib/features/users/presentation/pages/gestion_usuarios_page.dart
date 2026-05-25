import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/register_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/users_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/user_form_page.dart'; // Importación necesaria para navegar

import 'package:imprenta_fuentes/features/auth/presentation/pages/register_page.dart';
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
    
    // Filtrar localmente por RUT o por Nombre
    final filteredUsers = usersViewModel.users.where((user) {
      final query = _searchQuery.toLowerCase();
      return user.nombre.toLowerCase().contains(query) ||
             user.rut.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); 
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Gestión de Usuarios', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '[ Administrador ]',
                style: TextStyle(fontSize: 14, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, 
      ),
      body: usersViewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: '🔍 Buscar por RUT o Nombre...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredUsers.isEmpty
                      ? const Center(child: Text('No se encontraron usuarios.'))
                      : ListView.builder(
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];
                            final esElMismoAdmin = user.rut == widget.adminRut;

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              elevation: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.person, color: Colors.grey, size: 24),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '👤 ${user.nombre} (${user.rut})',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text('Cargo: ${user.cargo}   |   Rol: ${user.rol}'),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Text('Estado: '),
                                            Text(
                                              user.isActive ? 'Activo' : 'Inactivo',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: user.isActive ? Colors.green : Colors.red,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.circle,
                                              size: 14,
                                              color: user.isActive ? Colors.green : Colors.red,
                                            ),
                                          ],
                                        ),
                                        if (!esElMismoAdmin)
                                          Row(
                                            children: [
                                              TextButton.icon(
                                                // 🔄 SOLUCIÓN IMPLEMENTADA: Ahora navega a la página completa pasando el usuario
                                                onPressed: () async {
                                                  await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => UserFormPage(user: user),
                                                    ),
                                                  );
                                                  // Al regresar refrescamos la lista automáticamente
                                                  if (context.mounted) {
                                                    context.read<UsersViewModel>().loadUsers();
                                                  }
                                                },
                                                icon: const Icon(Icons.settings, size: 16, color: Colors.blueGrey),
                                                label: const Text(' Editar', style: TextStyle(color: Colors.blueGrey)),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.delete, color: Colors.red),
                                                onPressed: () => _confirmDelete(user),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
    
  }

  void _confirmDelete(UserProfile user) {
    final vm = context.read<UsersViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar Usuario?'),
        content: Text('¿Deseas aplicar la eliminación lógica al usuario ${user.nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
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
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
  }

  void _showSafeSnackBar(ScaffoldMessengerState messenger, String msg, {required bool isError}) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}