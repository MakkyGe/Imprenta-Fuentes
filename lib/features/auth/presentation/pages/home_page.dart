import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/auth_listener.dart';
import 'package:imprenta_fuentes/features/security/data/datasources/permissions_remote_datasource.dart';
import 'package:imprenta_fuentes/features/security/data/repositories/permissions_repository_impl.dart';
import 'package:imprenta_fuentes/features/security/presentation/pages/permissions_page.dart';
import 'package:imprenta_fuentes/features/security/presentation/viewmodels/permissions_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/data/datasources/audit_firestore_datasource.dart';
import 'package:imprenta_fuentes/features/users/data/datasources/user_firestore_datasource.dart';
import 'package:imprenta_fuentes/features/users/data/repositories/user_profile_repository_impl.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/deactivate_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/delete_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/edit_user_profile_usecase.dart';
// --- AÑADIDO: Importación del caso de uso de creación ---
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/security/domain/usecases/get_permissions_by_role_usecase.dart';
import 'package:imprenta_fuentes/features/security/domain/usecases/update_role_permission_usecase.dart';
import 'package:imprenta_fuentes/features/profile/presentation/pages/my_profile_page.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/gestion_usuarios_page.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/users_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';

class HomePage extends StatefulWidget {
  final String role;

  const HomePage({
    super.key,
    required this.role,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      listenToPermissionChanges(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final loginViewModel = Provider.of<LoginViewModel>(context);
    final userSession = loginViewModel.currentUser;

    final String adminRut = userSession?.rut ?? 'Sin RUT';
    final String userName = userSession?.nombre ?? 'Usuario';
    final bool isAdministrator = userSession?.role == 'Administrador';

    final datasource = UserFirestoreDatasource();
    final repository = UserProfileRepositoryImpl(datasource: datasource);
    final auditDatasource = AuditFirestoreDatasource();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Panel de Control',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6, // Un poco más de espacio vertical para las dos líneas
                ),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end, // Alinea el texto a la derecha
                  children: [
                    Text(
                      userName, // Muestra el nombre arriba
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2), // Un mini respiro entre el nombre y el RUT
                    Text(
                      'RUT: $adminRut', // Muestra el RUT abajo
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white70, // Un tono más suave para el RUT
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text(
              '¡Bienvenido, ${userSession?.role ?? "Usuario"}!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Rol asignado: ${userSession?.role ?? "Sin Rol"}',
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),
            if (isAdministrator) ...[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.people_alt_rounded,
                    color: Color(0xFF1A5276),
                    size: 32,
                  ),
                  title: const Text(
                    'Gestión de Usuarios',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Administrar, editar y dar de baja perfiles.',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => UsersViewModel(
                            repository: repository,
                            editUseCase: EditUserProfileUseCase(repository, auditDatasource),
                            deactivateUseCase: DeactivateUserProfileUseCase(repository),
                            deleteUseCase: DeleteUserProfileUseCase(repository, auditDatasource),
                            createUseCase: CreateUserProfileUseCase(repository), // AÑADIDO AQUÍ
                          )..loadUsers(),
                          child: GestionUsuariosPage(adminRut: adminRut),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.assignment_outlined,
                    color: Color(0xFF1A5276),
                    size: 32,
                  ),
                  title: const Text(
                    'Órdenes de Trabajo',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Ver listado y cambiar el estado de las órdenes.',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.pushNamed(context, '/work_orders');
                  },
                ),
              ),
              const SizedBox(height: 16),
              
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) {
                        final permissionsRepo = PermissionsRepositoryImpl(PermissionsRemoteDatasource());
                        return ChangeNotifierProvider(
                          create: (_) => PermissionsViewModel(
                            GetPermissionsByRoleUseCase(permissionsRepo),
                            UpdateRolePermissionUseCase(permissionsRepo),
                          ), 
                          child: const PermissionsPage(),
                        );
                      },
                    ),
                  );
                },
                icon: const Icon(Icons.shield_outlined),
                label: const Text('Seguridad y Permisos'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyProfilePage(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline),
                label: const Text('Mi Perfil'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/attendance',
                    arguments: adminRut,
                  );
                },
                icon: const Icon(Icons.co_present_outlined),
                label: const Text('Registro de Asistencia'),
              ),
            ] else ...[
              Card(
                color: Colors.amber.shade50,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.amber.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        color: Colors.amber,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Módulos de gestión restringidos. Tu nivel de acceso actual no te permite auditar ni modificar cuentas de usuarios.',
                          style: TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.assignment_outlined,
                    color: Color(0xFF1A5276),
                    size: 32,
                  ),
                  title: const Text(
                    'Órdenes de Trabajo',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Ver listado y cambiar el estado de las órdenes asignadas.',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.pushNamed(context, '/work_orders');
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyProfilePage(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline),
                label: const Text('Mi Perfil'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/attendance',
                    arguments: adminRut,
                  );
                },
                icon: const Icon(Icons.co_present_outlined),
                label: const Text('Registro de Asistencia'),
              ),
            ],
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
              icon: const Icon(Icons.logout_rounded),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              label: const Text('Cerrar Sesión Activa'),
            ),
          ],
        ),
      ),
    );
  }
}