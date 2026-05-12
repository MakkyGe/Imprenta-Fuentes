import 'package:flutter/material.dart';
import '../widgets/auth_text_field.dart';
import '../viewmodels/login_viewmodel.dart';
import 'package:provider/provider.dart'; 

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
      final inputRut = _rutController.text.trim();
      final errorMessage = await vm.login(inputRut, _passwordController.text);
      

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
        // Enviamos el RUT del administrador logueado como argumento a la vista Home
        Navigator.pushReplacementNamed(
          context, 
          '/home', 
          arguments: inputRut,
        );
      }
    } else {
      debugPrint("Formulario no válido");
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LoginViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Inicio de Sesión - Imprenta Fuentes')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AuthTextField(
                controller: _rutController,
                label: 'RUT (con guión y dígito verificador)',
                validator: _validateRut,
              ),
              const SizedBox(height: 20),
              AuthTextField(
                controller: _passwordController,
                label: 'Contraseña (8 o más caractéres)',
                isPassword: true,
              ),
              const SizedBox(height: 30),
              
              // Mostrar Spinner o Botón
              vm.isLoading 
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () => _onLogin(vm),
                    child: const Text('Ingresar'),
                  ),

              const SizedBox(height: 10),

              // Simulación: Recuperar contraseña
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enlace enviado al correo')),
                  );
                },
                child: const Text('¿Olvidaste tu contraseña? Recuperar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}