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
        final bool isInactive = errorMessage.contains('inactiva');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage, style: const TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: isInactive ? Colors.orange.shade800 : Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        Navigator.pushReplacementNamed(
          context, 
          '/home', 
          arguments: inputRut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<LoginViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Inicio de Sesión - Imprenta Fuentes')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🗑️ Se ha eliminado el Icono de impresora y el SizedBox superior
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
                const SizedBox(height: 30),
                
                vm.isLoading 
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A5276),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                        ),
                        onPressed: () => _onLogin(vm),
                        child: const Text('Ingresar', style: TextStyle(fontSize: 16)),
                      ),
                    ),

                const SizedBox(height: 20),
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
      ),
    );
  }
}