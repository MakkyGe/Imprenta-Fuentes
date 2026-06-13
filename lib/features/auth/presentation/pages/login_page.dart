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

  // 🎨 Paleta de colores institucional (Extraída de image_cbb382.png)
  static const Color azulCorporativo = Color(0xFF1A4D6C); // El azul del AppBar superior
  static const Color fondoGrisClaro = Color(0xFFF8F9FA);   // Fondo general de la app
  static const Color textoOscuro = Color(0xFF212529);       // Títulos principales
  static const Color textoSecundario = Color(0xFF6C757D);   // Etiquetas y subtítulos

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
      backgroundColor: fondoGrisClaro, // Fondo homogéneo con el resto del ERP
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            // 🖥️ Fijamos un ancho máximo para evitar la vista estirada en Windows (image_cbb3ff.png)
            constraints: const BoxConstraints(maxWidth: 450),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0), // Radio elegante idéntico a tus tarjetas
              border: Border.all(color: const Color(0xFFE9ECEF), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // LOGO CORPORATIVO (Ajustado en tamaño proporcional)
                    Center(
                      child: Image.asset(
                        'assets/images/ImprentaFuentes.png',
                        height: 95,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // IDENTIDAD DEL SISTEMA (Tipografía limpia)
                    const Text(
                      'Inicio de Sesión',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textoOscuro,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Imprenta Fuentes Cía. Ltda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // CAMPO: RUT (Usa tu AuthTextField)
                    AuthTextField(
                      controller: _rutController,
                      label: 'RUT (con guión y dígito verificador)',
                      validator: RutValidator.validate,
                    ),
                    const SizedBox(height: 20),

                    // CAMPO: CONTRASEÑA (Usa tu AuthTextField)
                    AuthTextField(
                      controller: _passwordController,
                      label: 'Contraseña',
                      isPassword: true,
                      validator: (val) => val == null || val.isEmpty ? 'Ingresa tu contraseña' : null,
                    ),
                    const SizedBox(height: 32),

                    // BOTÓN INGRESO O CARGA (Estilizado con el color de la barra superior)
                    vm.isLoading
                        ? const Center(child: CircularProgressIndicator(color: azulCorporativo))
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: azulCorporativo,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () => _onLogin(vm),
                            child: const Text(
                              'Ingresar al Sistema',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                    const SizedBox(height: 16),

                    // RECUPERAR CONTRASEÑA
                    TextButton(
                      onPressed: () => _showRecoveryDialog(context, vm),
                      style: TextButton.styleFrom(
                        foregroundColor: azulCorporativo,
                        splashFactory: NoSplash.splashFactory,
                      ),
                      child: const Text(
                        '¿Olvidaste tu contraseña? Recuperar',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
              style: ElevatedButton.styleFrom(backgroundColor: azulCorporativo, foregroundColor: Colors.white),
              child: const Text('Enviar'),
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isEmpty) return;

                Navigator.of(dialogContext).pop(); 

                final exito = await vm.recoverPassword(email);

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