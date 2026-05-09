import 'package:flutter/material.dart';
import '../widgets/auth_text_field.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear Cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            AuthTextField(controller: TextEditingController(), label: 'Nombre Completo'), // Controllers nulos por ahora
            const SizedBox(height: 15),
            AuthTextField(controller: TextEditingController(), label: 'RUT'),
            const SizedBox(height: 15),
            AuthTextField(controller: TextEditingController(), label: 'Correo Electrónico'),
            const SizedBox(height: 15),
            AuthTextField(controller: TextEditingController(), label: 'Contraseña', isPassword: true),
            const SizedBox(height: 15),
            AuthTextField(controller: TextEditingController(), label: 'Repetir Contraseña', isPassword: true),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Registrarse'),
            ),
          ],
        ),
      ),
    );
  }
}