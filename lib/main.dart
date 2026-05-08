import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Ajustar estas rutas según el nombre de tu proyecto
// Si tu proyecto se llama 'imprenta_fuentes', las rutas serían:
import 'package:imprenta_fuentes/features/auth/presentation/pages/login_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/login_viewmodel.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/register_page.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/home_page.dart';
void main() {
  runApp(
    
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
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
      
      // CONFIGURACIÓN DE MATERIAL 3 Y PALETA DE COLORES

      
      theme: ThemeData(
        useMaterial3: true,
        
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A5276), 
          brightness: Brightness.light,
        ),
        
        // Personalización global de botones 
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
      },
    );
  }
}