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

  // 👇 FUNCIÓN AUXILIAR: Normaliza el RUT al formato estricto Cuerpo-DV (ej: "12345678-9")
  String _formatRutForLogin(String rawRut) {
    String clean = rawRut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
    if (clean.length < 2) return clean;
    
    String body = clean.substring(0, clean.length - 1);
    String dv = clean.substring(clean.length - 1);
    return '$body-$dv';
  }

  void _onLogin(LoginViewModel vm) async {
    if (_formKey.currentState!.validate()) {
      // 👇 SOLUCIÓN: Formateamos la entrada del usuario antes de enviarla a Firebase
      final inputRut = _formatRutForLogin(_rutController.text);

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
        final currentRole = vm.currentUser?.role;

        // 👇 SOLUCIÓN: Validamos ambas variantes de string para el rol de Administrador
        if (currentRole == 'Administrador' || currentRole == 'Admin') {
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
            crossAxisAlignment: CrossAxisAlignment.center,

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
                label: 'RUT (con guión y dígito verificador)',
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
                onPressed: () => _showRecoveryDialog(context, vm),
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

  Future<void> _showRecoveryDialog(BuildContext context, LoginViewModel vm) async {
  final TextEditingController emailController = TextEditingController();

  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Recuperar contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ingresa el correo electrónico asociado a tu cuenta.'),
            const SizedBox(height: 10),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () {
              Navigator.of(dialogContext).pop(); 
            },
          ),
          ElevatedButton(
            child: const Text('Enviar'),
            onPressed: () async {
              final email = emailController.text.trim();
              if (email.isEmpty) return;

              // Cerramos el cuadro de diálogo
              Navigator.of(dialogContext).pop(); 

              // Llamamos al ViewModel (usando el vm que pasamos como parámetro)
              final exito = await vm.recoverPassword(email);

              // Mostramos el SnackBar de resultado (Asegurando que el widget siga montado)
              if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(exito 
                        ? 'Enlace enviado exitosamente.' 
                        : 'Error al enviar enlace. Revisa el correo.'),
                      backgroundColor: exito ? Colors.green : Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              }
            },
          ),
        ],
      );
    },
  );
}


}