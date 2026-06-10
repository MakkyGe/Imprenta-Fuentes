import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/auth_text_field.dart';
import '../viewmodels/login_viewmodel.dart';
import 'home_page.dart';

import 'package:imprenta_fuentes/core/utils/rut_validator.dart';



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
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inicio de Sesión',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            Text(
              'Acceso al sistema',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              
              // LOGO NUEVO
              Center(
                child: Image.asset(
                  'assets/images/ImprentaFuentes2.png',
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),
              
              const SizedBox(height: 32),

              Card(
                color: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.lock_outline_rounded, color: Color(0xFF0056B3)),
                          SizedBox(width: 8),
                          Text(
                            'Credenciales',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32, color: Color(0xFFE5E7EB)),
                      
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
                        validator: (val) => val == null || val.isEmpty ? 'Ingresa tu contraseña' : null,
                      ),
                      const SizedBox(height: 32),

                      // BOTÓN LOGIN
                      vm.isLoading
                          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0056B3)))
                          : ElevatedButton.icon(
                              onPressed: () => _onLogin(vm),
                              icon: const Icon(Icons.login_rounded, size: 20, color: Colors.white),
                              label: const Text(
                                'Ingresar',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0056B3),
                                foregroundColor: Colors.white,
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                      
                      const SizedBox(height: 16),

                      // RECUPERAR PASSWORD
                      TextButton(
                        onPressed: () => _showRecoveryDialog(context, vm),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF1A5276),
                        ),
                        child: const Text(
                          '¿Olvidaste tu contraseña? Recuperar',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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