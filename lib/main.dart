import 'package:imprenta_fuentes/features/auth/data/datasources/auth_firebase_datasource.dart';
import 'package:imprenta_fuentes/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:imprenta_fuentes/features/auth/domain/usecases/send_password_reset_usecase.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/data/datasources/user_firestore_datasource.dart';
import 'package:imprenta_fuentes/features/users/data/repositories/user_profile_repository_impl.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/admin_profile_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/users_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/profile_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/get_my_profile_usecase.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

// Casos de Uso
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/edit_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/deactivate_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/delete_user_profile_usecase.dart';

// 👇 IMPORTACIÓN AGREGADA: Necesaria para el flujo de auditoría que piden tus UseCases
import 'package:imprenta_fuentes/features/users/data/datasources/audit_firestore_datasource.dart';

import 'package:imprenta_fuentes/features/auth/presentation/pages/login_page.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/gestion_usuarios_page.dart';
import 'package:imprenta_fuentes/features/users/data/datasources/user_mock_datasource.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/security/presentation/pages/permissions_page.dart';
import 'package:imprenta_fuentes/features/profile/presentation/pages/my_profile_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:imprenta_fuentes/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 1. Inicializamos el origen de datos de auditoría requerido
  final auditDatasource = AuditFirestoreDatasource();

  // 2. Inicializamos el repositorio de perfiles
  final userRepository = UserProfileRepositoryImpl(
    datasource: UserFirestoreDatasource(),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(
            authRepository: AuthRepositoryImpl(
              datasource: AuthFirebaseDatasource(),
            ),
            sendPasswordResetUseCase: SendPasswordResetUseCase(
              AuthRepositoryImpl(datasource: AuthFirebaseDatasource()),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProfileViewModel(
            repository: userRepository,
            authDatasource: AuthFirebaseDatasource(),
          ),
        ),
        // 👇 CONFIGURACIÓN FIEL A TUS CONSTRUCTORES REALES
        ChangeNotifierProvider(
          create: (_) => UsersViewModel(
            repository: userRepository,
            createUseCase: CreateUserProfileUseCase(userRepository),
            deactivateUseCase: DeactivateUserProfileUseCase(userRepository),
            // Estos dos reciben tanto el repositorio como la auditoría:
            editUseCase: EditUserProfileUseCase(
              userRepository,
              auditDatasource,
            ),
            deleteUseCase: DeleteUserProfileUseCase(
              userRepository,
              auditDatasource,
            ),
          ),
        ),

        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(
            getMyProfileUseCase: GetMyProfileUseCase(
              UserProfileRepositoryImpl(datasource: UserFirestoreDatasource()),
            ),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class HomePage extends StatelessWidget {
  final String role;

  const HomePage({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final String adminRut =
        (ModalRoute.of(context)?.settings.arguments as String?) ?? '12345678-9';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Panel de Control',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'RUT: $adminRut',
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),

      body: FutureBuilder<UserProfile?>(
        future: UserMockDatasource().getProfileByRut(adminRut),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final userSession = snapshot.data;
          final bool isAdministrator = userSession?.rol == 'Administrador';

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  '¡Bienvenido, ${userSession?.nombre ?? "Usuario"}!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Rol asignado: ${userSession?.rol ?? role}',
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
                        'Administrar, editar y dar de baja perfiles de operarios.',
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/gestion_usuarios',
                          arguments: adminRut,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PermissionsPage(),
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
                          Expanded(
                            child: Text(
                              'Módulos de gestión restringidos. Tu nivel de acceso actual no te permite auditar ni modificar cuentas de usuarios.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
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
                ],

                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  icon: const Icon(Icons.logout_rounded),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.errorContainer,
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  label: const Text('Cerrar Sesión Activa'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Imprenta Fuentes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A5276)),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(role: 'Operario'),
        '/gestion_usuarios': (context) {
          final adminRut = (ModalRoute.of(context)?.settings.arguments as String?) ?? '12345678-9';
          return GestionUsuariosPage(adminRut: adminRut);
        },
      },
    );
  }
}
