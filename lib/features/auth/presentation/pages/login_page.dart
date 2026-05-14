import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/auth/presentation/pages/register_page.dart';
import '../widgets/auth_text_field.dart';
import '../viewmodels/login_viewmodel.dart';
import 'package:provider/provider.dart'; 
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _rutController = TextEditingController();
  final _passwordController = TextEditingController();

  // Validación básica del RUT 
  String? _validateRut(String? value) {
  if (value == null || value.isEmpty) {
    return 'Por favor, ingresa tu RUT';
  }
  if (value.length < 8) {
    return 'El RUT debe tener al menos 8 caracteres';
  }
  
  return null;
}

 void _onLogin(LoginViewModel vm) async {
  
  if (_formKey.currentState!.validate()) {
    
    final errorMessage = await vm.login(_rutController.text, _passwordController.text);
    
    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      if (vm.currentUser?.role == 'Administrador') {
        Navigator.pushReplacementNamed(context, '/admin_profile');
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomePage(role: vm.currentUser!.role),
          ),
        );
      }
    }
  } else {
    
    debugPrint("Formulario no válido");
  }
}


  @override
  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LoginViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio de Sesión - Imprenta Fuentes'),
        elevation: 0, // Un toque más limpio para el AppBar
      ),
      // Cambiamos Padding por SingleChildScrollView para evitar el Overflow
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0), // Un poco más de aire en los bordes
        child: Form(
          key: _formKey,
          child: Column(
            // Eliminamos el center para que no salte al abrir el teclado
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              
              // LOGO PROFESIONAL
              Image.asset(
                'assets/images/ImprentaFuentes.png',
                height: 140, // Un poco más grande para que destaque
                fit: BoxFit.contain,
              ),
              
              const SizedBox(height: 40),

              // CAMPOS DE TEXTO
              AuthTextField(
                controller: _rutController,
                label: 'RUT (con guión y dígito verificador)',
                validator: _validateRut,
              ),
              const SizedBox(height: 20),
              AuthTextField(
                controller: _passwordController,
                label: 'Contraseña',
                isPassword: true,
              ),
              
              const SizedBox(height: 40),
              
              // BOTÓN PRINCIPAL O CARGANDO
              vm.isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: () => _onLogin(vm),
                      child: const Text('Ingresar'),
                    ),

              const SizedBox(height: 15),

              // BOTÓN SECUNDARIO
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterPage()),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Crear Cuenta'),
              ),

              const SizedBox(height: 10),

              // RECUPERAR CONTRASEÑA
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enlace enviado al correo'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text('¿Olvidaste tu contraseña? Recuperar'),
              ),
              
              // Espacio extra al final para que el scroll se sienta natural
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}