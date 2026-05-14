import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/auth_text_field.dart';
import '../viewmodels/login_viewmodel.dart';

import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _rutController = TextEditingController();
  final _passwordController = TextEditingController();

  // ==========================
  // VALIDACIÓN RUT
  // ==========================
  String? _validateRut(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, ingresa tu RUT';
    }

    if (value.length < 8) {
      return 'El RUT debe tener al menos 8 caracteres';
    }

    return null;
  }

  // ==========================
  // LOGIN
  // ==========================
  void _onLogin(LoginViewModel vm) async {
    if (_formKey.currentState!.validate()) {
      final inputRut = _rutController.text.trim();

      final errorMessage = await vm.login(
        inputRut,
        _passwordController.text,
      );

      if (!mounted) return;

      // ERROR LOGIN
      if (errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),

            backgroundColor:
                Theme.of(context).colorScheme.error,

            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      // LOGIN CORRECTO
      else {
        // ADMINISTRADOR
        if (vm.currentUser?.role == 'Administrador') {
          Navigator.pushReplacementNamed(
            context,
            '/admin_profile',
          );
        }

        // USUARIO NORMAL
        else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomePage(
                role: vm.currentUser!.role,
              ),
              settings: RouteSettings(
                arguments: inputRut,
              ),
            ),
          );
        }
      }
    } else {
      debugPrint('Formulario no válido');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LoginViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inicio de Sesión - Imprenta Fuentes',
        ),
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.center,

            children: [
              const SizedBox(height: 20),

              // ==========================
              // LOGO
              // ==========================
              Image.asset(
                'assets/images/ImprentaFuentes.png',
                height: 140,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 40),

              // ==========================
              // RUT
              // ==========================
              AuthTextField(
                controller: _rutController,

                label:
                    'RUT (con guión y dígito verificador)',

                validator: _validateRut,
              ),

              const SizedBox(height: 20),

              // ==========================
              // PASSWORD
              // ==========================
              AuthTextField(
                controller: _passwordController,
                label: 'Contraseña',
                isPassword: true,
              ),

              const SizedBox(height: 40),

              // ==========================
              // BOTÓN LOGIN
              // ==========================
              vm.isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: () => _onLogin(vm),

                      child: const Text(
                        'Ingresar',
                      ),
                    ),

              const SizedBox(height: 15),

              // ==========================
              // REGISTRO
              // ==========================
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const RegisterPage(),
                    ),
                  );
                },

                style: OutlinedButton.styleFrom(
                  minimumSize:
                      const Size(double.infinity, 50),
                ),

                child: const Text(
                  'Crear Cuenta',
                ),
              ),

              const SizedBox(height: 10),

              // ==========================
              // RECUPERAR PASSWORD
              // ==========================
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enlace enviado al correo',
                      ),

                      behavior:
                          SnackBarBehavior.floating,
                    ),
                  );
                },

                child: const Text(
                  '¿Olvidaste tu contraseña? Recuperar',
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}