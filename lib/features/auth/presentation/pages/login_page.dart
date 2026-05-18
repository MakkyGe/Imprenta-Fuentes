import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/auth_text_field.dart';
import '../viewmodels/login_viewmodel.dart';
import 'home_page.dart';

import 'package:imprenta_fuentes/core/utils/rut_validator.dart';
import 'package:imprenta_fuentes/core/utils/password_validator.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _rutController = TextEditingController();
  final _passwordController = TextEditingController();

 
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
        final bool isInactive = errorMessage.contains('inactiva');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage, style: const TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: isInactive ? Colors.orange.shade800 : Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }

      // LOGIN CORRECTO
      else {
        // ADMINISTRADOR
        if (vm.currentUser?.role == 'Administrador') {
          // 1. Instanciamos el Provider
          final loginViewModel = Provider.of<LoginViewModel>(context, listen: false);


          final role = loginViewModel.currentUser?.role ?? 'Operario';


          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomePage(role: role),
              ),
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

              // LOGO
              
              Image.asset(
                'assets/images/ImprentaFuentes.png',
                height: 140,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 40),

              // RUT
              
              AuthTextField(
                controller: _rutController,

                label:
                    'RUT (con guión y dígito verificador)',

                validator: RutValidator.validate,
              ),

              const SizedBox(height: 20),

              // PASSWORD
        
              AuthTextField(
                controller: _passwordController,
                label: 'Contraseña',
                isPassword: true,
                validator: PasswordValidator.validate,
              ),

              const SizedBox(height: 40),

              // BOTÓN LOGIN

              vm.isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: () => _onLogin(vm),

                      child: const Text(
                        'Ingresar',
                      ),
                    ),

              const SizedBox(height: 15),

              // RECUPERAR PASSWORD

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