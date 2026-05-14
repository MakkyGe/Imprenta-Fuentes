import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/firebase_options.dart';
import 'package:provider/provider.dart';

// Capa de Datos (Data)
import 'package:imprenta_fuentes/features/auth/data/datasources/auth_firebase_datasource.dart';
import 'package:imprenta_fuentes/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:imprenta_fuentes/features/users/data/datasources/user_firestore_datasource.dart';
import 'package:imprenta_fuentes/features/security/data/datasources/permissions_remote_datasource.dart';
import 'package:imprenta_fuentes/features/security/data/repositories/permissions_repository_impl.dart';

// Capa de Presentación (Presentation)
import 'package:imprenta_fuentes/features/auth/presentation/pages/login_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/register_page.dart';

// Capa Users
import 'package:imprenta_fuentes/features/users/data/repositories/user_profile_repository_impl.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/admin_profile_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/admin_profile_page.dart';
import 'package:imprenta_fuentes/features/security/presentation/viewmodels/permissions_viewmodel.dart';
import 'package:imprenta_fuentes/features/security/presentation/pages/permissions_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  
  );
  final authDatasource = AuthFirebaseDatasource();
  final authRepository = AuthRepositoryImpl(authDatasource);

  final userDatasource = UserFirestoreDatasource();
  final userRepository = UserProfileRepositoryImpl(datasource: userDatasource);

  final permissionsDatasource = PermissionsRemoteDatasource();
  final permissionsRepository = PermissionsRepositoryImpl(permissionsDatasource);

 
  runApp(
    MultiProvider(
      providers: [
        // 2. Inyectar el repositorio en el ViewModel
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(authRepository: authRepository),
        ),
        // Proveedor del ViewModel de Admin
        ChangeNotifierProvider(
          create: (_) => AdminProfileViewModel(
            repository: userRepository,
            authDatasource: authDatasource,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PermissionsViewModel(permissionsRepository),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Imprenta Fuentes',
      debugShowCheckedModeBanner: false,

      // Configuración estética (Material 3 y Colores)
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A5276),
          brightness: Brightness.light,
        ),

        // Estilo global para los botones del sistema
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      // Definición de rutas y página de inicio
      home: const LoginPage(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/admin_profile': (context) => const AdminProfilePage(),
        '/security': (context) => const PermissionsPage(),
      },
    );
  }
}
