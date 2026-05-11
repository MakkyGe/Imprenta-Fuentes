import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Capa de Datos (Data)
import 'package:imprenta_fuentes/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:imprenta_fuentes/features/auth/data/repositories/auth_repository_impl.dart';

// Capa de Presentación (Presentation)
import 'package:imprenta_fuentes/features/auth/presentation/pages/login_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/register_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/home_page.dart';

// Capa Users
import 'package:imprenta_fuentes/features/users/data/datasources/user_mock_datasource.dart';
import 'package:imprenta_fuentes/features/users/data/repositories/user_profile_repository_impl.dart';
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/admin_profile_viewmodel.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/admin_profile_page.dart';

void main() {
  // 1. Instanciar las dependencias antes de lanzar la App
  // Esto permite que el flujo de datos sea: Datasource -> Repository -> ViewModel
  final authDatasource = AuthMockDatasource();
  final authRepository = AuthRepositoryImpl(authDatasource);

  final userDatasource = UserMockDatasource();
  final userRepository = UserProfileRepositoryImpl(datasource: userDatasource);

  runApp(
    MultiProvider(
      providers: [
        // 2. Inyectar el repositorio en el ViewModel
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(authRepository: authRepository),
        ),
        // Proveedor del ViewModel de Admin
        ChangeNotifierProvider(
          create: (_) => AdminProfileViewModel(repository: userRepository),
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
        '/home': (context) => const HomePage(),
        '/admin_profile': (context) => const AdminProfilePage(),
      },
    );
  }
}
