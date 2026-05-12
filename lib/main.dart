import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --- CAPA DE DATOS: AUTH ---
import 'package:imprenta_fuentes/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:imprenta_fuentes/features/auth/data/repositories/auth_repository_impl.dart';

// --- CAPA DE DATOS: USERS ---
import 'package:imprenta_fuentes/features/users/data/datasource/user_profile_mock_datasource.dart';
import 'package:imprenta_fuentes/features/users/data/repositories/user_profile_repository_impl.dart';

// --- CAPA DE DOMINIO: USERS (Casos de uso) ---
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/edit_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/deactivate_user_profile_usecase.dart'; // <-- Importado
import 'package:imprenta_fuentes/features/users/domain/usecases/delete_user_profile_usecase.dart';

// --- CAPA DE PRESENTACIÓN (Presentation) ---
import 'package:imprenta_fuentes/features/auth/presentation/pages/login_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/register_viewmodel.dart'; 
import 'package:imprenta_fuentes/features/users/presentation/viewmodels/users_viewmodel.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/register_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/home_page.dart';
import 'package:imprenta_fuentes/features/users/presentation/pages/gestion_usuarios_page.dart';

void main() {
  // 1. Instanciar dependencias de Autenticación
  final authDatasource = AuthMockDatasource();
  final authRepository = AuthRepositoryImpl(authDatasource);

  // 2. Instanciar dependencias de Gestión de Usuarios
  final userProfileDatasource = UserProfileMockDatasource();
  final userProfileRepository = UserProfileRepositoryImpl(userProfileDatasource);
  
  // Casos de Uso del módulo de usuarios
  final createUserProfileUseCase = CreateUserProfileUseCase(userProfileRepository);
  final editUserProfileUseCase = EditUserProfileUseCase(userProfileRepository);
  final deactivateUserProfileUseCase = DeactivateUserProfileUseCase(userProfileRepository);
  final deleteUserProfileUseCase = DeleteUserProfileUseCase(userProfileRepository);

  runApp(
    MultiProvider(
      providers: [
        // Inyectar ViewModel de Inicio de Sesión
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(authRepository: authRepository),
        ),
        
        // Inyectar ViewModel de Registro
        ChangeNotifierProvider(
          create: (_) => RegisterViewModel(
            createUserProfileUseCase: createUserProfileUseCase,
          ),
        ),

        // Inyectar el ViewModel de Gestión de Usuarios mapeando los parámetros correctos
        ChangeNotifierProvider(
          create: (_) => UsersViewModel(
            repository: userProfileRepository, 
            editUseCase: editUserProfileUseCase, 
            deactivateUseCase: deactivateUserProfileUseCase, 
            deleteUseCase: deleteUserProfileUseCase, 
          ),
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
      
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A5276), 
          brightness: Brightness.light,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      
      home: const LoginPage(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/gestion_usuarios': (context) {
          final adminRut = ModalRoute.of(context)!.settings.arguments as String;
          return GestionUsuariosPage(adminRut: adminRut);
        },
      },
    );
  }
}