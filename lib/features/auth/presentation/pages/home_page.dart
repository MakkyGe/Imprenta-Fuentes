import 'dart:async';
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
  StreamSubscription? _permissionSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _permissionSubscription = listenToPermissionChanges(context);
    });
  }

  @override
  void dispose() {
    _permissionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginViewModel = Provider.of<LoginViewModel>(context);
    final userSession = loginViewModel.currentUser;

    final String adminRut = userSession?.rut ?? 'Sin RUT';
    final String userName = userSession?.nombre ?? 'Usuario';
    final String userRole = userSession?.role ?? 'Sin Rol';
    final bool isAdministrator = userRole == 'Administrador';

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
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              mainAxisSize: MainAxisSize.min, 
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      userName, 
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2), 
                    Text(
                      'RUT: $adminRut', 
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12), 
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : '',
                    style: const TextStyle(
                      color: Color(0xFF1A5276), 
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                '¡Bienvenido, $userRole!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Rol asignado: $userRole',
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 30),
              if (isAdministrator) ...[
                const SizedBox(height: 8),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.co_present_outlined,
                      color: Color(0xFF1A5276),
                      size: 32,
                    ),
                    title: const Text(
                      'Registro de Asistencia',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Marcar tu entrada y salida del turno.',
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/attendance',
                        arguments: {
                          'userRut': adminRut,
                          'userRole': userRole,
                        },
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
                              createUseCase: CreateUserProfileUseCase(repository),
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
                      Icons.shield_outlined,
                      color: Color(0xFF1A5276),
                      size: 32,
                    ),
                    title: const Text(
                      'Seguridad y Permisos',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Gestionar roles y configuración del sistema.',
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () {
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
                      Icons.person_outline,
                      color: Color(0xFF1A5276),
                      size: 32,
                    ),
                    title: const Text(
                      'Mi Perfil',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Ver tu información personal.',
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyProfilePage(),
                        ),
                      );
                    },
                  ),
                ),
              ] else ...[
                const SizedBox(height: 8),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.co_present_outlined,
                      color: Color(0xFF1A5276),
                      size: 32,
                    ),
                    title: const Text(
                      'Registro de Asistencia',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Marcar tu entrada y salida del turno.',
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context, 
                        '/attendance', 
                        arguments: {
                          'userRut': adminRut,
                          'userRole': userRole,
                        },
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
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.person_outline,
                      color: Color(0xFF1A5276),
                      size: 32,
                    ),
                    title: const Text(
                      'Mi Perfil',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Ver tu información personal.',
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyProfilePage(),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () async {
                  final vm = Provider.of<LoginViewModel>(context, listen: false);
                  await vm.logout();
                  if (!context.mounted) return;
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
      ),
    );
  }
}