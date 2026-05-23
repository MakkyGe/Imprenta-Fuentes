import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/user_profile.dart';
import '../viewmodels/users_viewmodel.dart';

class UserFormPage extends StatefulWidget {
  final UserProfile? user;

  const UserFormPage({
    super.key,
    this.user,
  });

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _rutController = TextEditingController();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _sueldoController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _selectedCargo;
  String? _selectedRol;

  // Lista de cargos homologada con tu base de datos Firebase
  final List<String> _cargos = [
    'Administrador',
    'Jefe',
    'Jefe de Producción',
    'Operario',
  ];

  // Lista de roles homologada para evitar errores de mapeo (pantalla roja)
  final List<String> _roles = [
    'Admin',
    'Administrador',
    'Usuario',
    'Jefe',
    'Operario',
  ];

  @override
  void initState() {
    super.initState();

    if (widget.user != null) {
      _rutController.text = widget.user!.rut;
      _nombreController.text = widget.user!.nombre;
      _correoController.text = widget.user!.correo;
      _sueldoController.text = widget.user!.sueldoBase.toString();
      _passwordController.text = widget.user!.password;

      // Validamos dinámicamente si el valor de la DB existe en nuestras listas, 
      // si no, lo agregamos temporalmente para evitar que el Dropdown explote.
      if (_cargos.contains(widget.user!.cargo)) {
        _selectedCargo = widget.user!.cargo;
      } else if (widget.user!.cargo.isNotEmpty) {
        _cargos.add(widget.user!.cargo);
        _selectedCargo = widget.user!.cargo;
      }

      if (_roles.contains(widget.user!.rol)) {
        _selectedRol = widget.user!.rol;
      } else if (widget.user!.rol.isNotEmpty) {
        _roles.add(widget.user!.rol);
        _selectedRol = widget.user!.rol;
      }
    }
  }

  @override
  void dispose() {
    _rutController.dispose();
    _nombreController.dispose();
    _correoController.dispose();
    _sueldoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _guardar() async {
    if (_formKey.currentState!.validate()) {
      final usersVm = Provider.of<UsersViewModel>(context, listen: false);

      final nuevoUsuario = UserProfile(
        rut: _rutController.text.trim(),
        nombre: _nombreController.text.trim(),
        correo: _correoController.text.trim(),
        cargo: _selectedCargo!,
        rol: _selectedRol!,
        sueldoBase: double.parse(_sueldoController.text),
        password: _passwordController.text.trim(),
        creadoPorUserId: 'admin',
        fechaCreacion: widget.user?.fechaCreacion ?? DateTime.now(),
        isActive: widget.user?.isActive ?? true,
      );

      String? error;

      if (widget.user == null) {
        error = await usersVm.createUser(nuevoUsuario, _passwordController.text, 'admin');
      } else {
        error = await usersVm.editUser(nuevoUsuario, 'admin');
      }

      if (!mounted) return;

      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.user == null
                ? '¡Usuario creado con éxito!'
                : '¡Perfil actualizado con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al procesar: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersVm = Provider.of<UsersViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.user == null ? 'Crear Perfil' : 'Editar Perfil',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _rutController,
                enabled: widget.user == null, // Bloqueado si estamos editando
                decoration: const InputDecoration(
                  labelText: 'RUT *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre Completo *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || !v.contains('@')) ? 'Correo inválido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña *',
                  helperText: 'Mínimo 8 caracteres',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Campo obligatorio';
                  }
                  if (v.length < 8) {
                    return 'La contraseña debe tener al menos 8 caracteres';
                  }
                  if (!v.contains(RegExp(r'[A-Z]'))) {
                    return 'Debe contener al menos una letra mayúscula';
                  }
                  if (!v.contains(RegExp(r'[0-9]'))) {
                    return 'Debe contener al menos un número';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCargo,
                decoration: const InputDecoration(
                  labelText: 'Cargo *',
                  border: OutlineInputBorder(),
                ),
                items: _cargos
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedCargo = v;
                  });
                },
                validator: (v) => v == null ? 'Seleccione cargo' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedRol,
                decoration: const InputDecoration(
                  labelText: 'Rol *',
                  border: OutlineInputBorder(),
                ),
                items: _roles
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedRol = v;
                  });
                },
                validator: (v) => v == null ? 'Seleccione rol' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sueldoController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'Sueldo Base (\$) *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: usersVm.isLoading ? null : _guardar,
                  child: usersVm.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Guardar Perfil'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}