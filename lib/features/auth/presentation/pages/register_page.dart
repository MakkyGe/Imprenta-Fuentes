import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:imprenta_fuentes/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:imprenta_fuentes/features/auth/presentation/viewmodels/register_viewmodel.dart';

import '../../../../core/utils/rut_validator.dart';
import '../../../../core/utils/password_validator.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  
  
  final _nombreController = TextEditingController();
  final _rutController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _sueldoBaseController = TextEditingController();

  
  String? _cargoSeleccionado;
  String? _rolSeleccionado;

  
  final List<String> _opcionesCargos = ['Administrador', 'Jefe', 'Operario'];
  final List<String> _opcionesRoles = ['Administrador', 'Jefe', 'Operario'];

  @override
  void dispose() {
    
    _nombreController.dispose();
    _rutController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    _sueldoBaseController.dispose();
    
    super.dispose();
  }

  void _onRegister(RegisterViewModel vm) async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _repeatPasswordController.text) {
        _showSnackBar('Las contraseñas no coinciden', isError: true);
        return;
      }
      

      
      const adminRutEnSesion = "12.345.678-9"; 

      final errorMessage = await vm.registerUser(
        rut: _rutController.text.trim(),
        nombre: _nombreController.text.trim(),
        correo: _correoController.text.trim(),
        cargo: _cargoSeleccionado!,
        rol: _rolSeleccionado!,
        adminRut: adminRutEnSesion, 
        password: _passwordController.text,
        confirmPassword: _repeatPasswordController.text, 
        sueldoBase: double.tryParse(_sueldoBaseController.text) ?? 0.0,
      );

      if (!mounted) return;

      if (errorMessage != null) {
        _showSnackBar(errorMessage, isError: true);
      } else {
        _showSnackBar('¡Usuario registrado exitosamente con logs de auditoría!', isError: false);
        Navigator.pop(context); 
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    
    final vm = Provider.of<RegisterViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Crear Cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AuthTextField(
                controller: _nombreController, 
                label: 'Nombre Completo',
                validator: (val) => val == null || val.isEmpty ? 'Ingresa el nombre completo' : null,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                controller: _rutController, 
                label: 'RUT (con guión y dígito verificador)',
                validator: RutValidator.validate,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                controller: _correoController, 
                label: 'Correo Electrónico',
                validator: (val) => val == null || !val.contains('@') ? 'Correo no válido' : null,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                controller: _passwordController, 
                label: 'Contraseña (8 o más caracteres y una mayúscula)', 
                isPassword: true,
                validator: PasswordValidator.validate,
              ),
              const SizedBox(height: 15),
              AuthTextField(
                controller: _repeatPasswordController,
                label: 'Repetir Contraseña',
                isPassword: true,
                validator: (val) {
                  if (val != _passwordController.text) {
                    return 'Las contraseñas no coinciden';
                  }
                  return null; 
                },
              ),
              const SizedBox(height: 25),


              DropdownButtonFormField<String>(
                initialValue: _cargoSeleccionado, 
                hint: const Text('Selecciona el Cargo'),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Cargo en la Empresa',
                ),
                items: _opcionesCargos.map((cargo) {
                  return DropdownMenuItem(value: cargo, child: Text(cargo));
                }).toList(),
                onChanged: (val) => setState(() => _cargoSeleccionado = val),
                validator: (val) => val == null ? 'Por favor selecciona un cargo' : null,
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                initialValue: _rolSeleccionado, 
                hint: const Text('Selecciona el Rol de Seguridad'),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Rol de Sistema',
                ),
                items: _opcionesRoles.map((rol) {
                  return DropdownMenuItem(value: rol, child: Text(rol));
                }).toList(),
                onChanged: (val) => setState(() => _rolSeleccionado = val),
                validator: (val) => val == null ? 'Por favor selecciona un rol de seguridad' : null,
              ),
              const SizedBox(height: 30),

              
              vm.isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () => _onRegister(vm),
                      child: const Text('Registrarse'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}