import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../security/presentation/pages/permissions_page.dart';

import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../../core/utils/rut_validator.dart';
import '../../domain/entities/user_profile.dart';
import '../viewmodels/admin_profile_viewmodel.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  final _rutController = TextEditingController();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String? _selectedCargo;
  String? _selectedRol;

  final List<String> _cargos = ['Administrador', 'Jefe', 'Operario'];
  final List<String> _roles = ['Administrador', 'Jefe', 'Operario'];

  @override
  void initState() {
    super.initState();
    // Limpiamos el estado del ViewModel al abrir la pantalla para evitar que 
    // se quede bloqueado si el usuario salió y volvió a entrar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProfileViewModel>(context, listen: false).resetForm();
    });
  }

  @override
  void dispose() {
    _rutController.dispose();
    _nombreController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRutChanged(String value, AdminProfileViewModel vm) async {
    if (RutValidator.validate(value) == null) {
      // Usamos el ViewModel para buscar a través del repositorio
      final profile = await vm.searchProfileLocal(value);
      
      if (profile != null) {
        _fillForm(profile);
      } else {
        setState(() {
          _formKey = GlobalKey<FormState>(); // Limpia el estado de validación para que los inputs no se pongan rojos
        });
        _clearFormExceptRut();
      }
    } else {
      // Si el RUT no es válido, aseguramos que el formulario esté en modo creación y vacío
      if (vm.isEditingMode) {
        vm.resetForm();
        _clearFormExceptRut();
      }
    }
  }

  void _fillForm(UserProfile profile) {
    _nombreController.text = profile.nombre;
    _correoController.text = profile.correo;
    setState(() {
      _selectedCargo = _cargos.contains(profile.cargo) ? profile.cargo : _cargos.first;
      _selectedRol = _roles.contains(profile.rol) ? profile.rol : _roles.first;
    });
  }

  void _clearFormExceptRut() {
    _nombreController.clear();
    _correoController.clear();
    setState(() {
      _selectedCargo = null;
      _selectedRol = null;
    });
  }

  void _onSave(AdminProfileViewModel vm) async {
    if (_formKey.currentState!.validate()) {
      final newProfile = UserProfile(
        rut: _rutController.text,
        nombre: _nombreController.text,
        correo: _correoController.text,
        cargo: _selectedCargo!,
        rol: _selectedRol!,
        isActive: vm.isEditingMode ? vm.currentProfile!.isActive : true,
        isDeleted: vm.isEditingMode ? vm.currentProfile!.isDeleted : false,
        fechaCreacion: vm.isEditingMode ? vm.currentProfile!.fechaCreacion : DateTime.now(),
        creadoPorUserId: vm.isEditingMode ? vm.currentProfile!.creadoPorUserId : 'admin_id',
        password: _passwordController.text,
      );

      final success = await vm.saveProfile(newProfile, _passwordController.text);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Perfil guardado con éxito' : 'Error al guardar'),
          backgroundColor: success ? Colors.green : Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _onDelete(AdminProfileViewModel vm) async {
    final confirmar = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // Obliga a elegir una opción
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar Eliminación'),
          content: Text('¿Estás seguro de que deseas eliminar el perfil de ${_rutController.text}? Esta acción desactivará su acceso.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      final success = await vm.deleteProfile(_rutController.text);
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Perfil eliminado exitosamente' : 'Error al eliminar'),
          backgroundColor: success ? Colors.green : Theme.of(context).colorScheme.error,
        ),
      );
      
      if (success) {
        setState(() {
          _formKey = GlobalKey<FormState>();
        });
        _rutController.clear();
        _clearFormExceptRut();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<AdminProfileViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Personal'),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PermissionsPage(),
                ),
              ),
              icon: const Icon(Icons.shield_outlined, size: 18),
              label: const Text(
                'Permisos',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF0056B3),
                backgroundColor: const Color(0xFF0056B3).withValues(alpha: 0.08),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction, // Feedback en tiempo real
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Búsqueda o Creación de Perfil',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // CAMPO RUT (Motor de la vista)
              TextFormField(
                controller: _rutController,
                readOnly: vm.isEditingMode, // Consistencia histórica: bloqueado al editar
                decoration: InputDecoration(
                  labelText: 'RUT (con guión y dígito verificador)',
                  border: const OutlineInputBorder(),
                  filled: vm.isEditingMode,
                  fillColor: vm.isEditingMode ? Colors.grey.shade200 : null,
                  suffixIcon: vm.isLoading ? const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ) : vm.isEditingMode ? IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Buscar otro RUT',
                    onPressed: () {
                      // Cambiar la llave destruye el formulario viejo y crea uno nuevo limpio sin errores
                      setState(() {
                        _formKey = GlobalKey<FormState>();
                      });
                      _rutController.clear();
                      _clearFormExceptRut();
                      vm.resetForm();
                    },
                  ) : null,
                ),
                validator: RutValidator.validate, // Feedback en tiempo real conectado a core
                onChanged: (value) => _onRutChanged(value, vm),
              ),
              
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              
              const Text(
                'Datos del Perfil',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // CAMPO NOMBRE
              AuthTextField(
                controller: _nombreController,
                label: 'Nombre completo',
                validator: (value) => value == null || value.isEmpty ? 'El nombre es obligatorio' : null,
              ),
              const SizedBox(height: 16),

              // CAMPO CORREO
              AuthTextField(
                controller: _correoController,
                label: 'Correo electrónico',
                validator: (value) {
                  if (value == null || value.isEmpty) return 'El correo es obligatorio';
                  if (!value.contains('@')) return 'Ingresa un correo válido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              AuthTextField(
                controller: _passwordController,
                label: 'Contraseña',
                isPassword: true,
                validator: (value) {
                  // 1. Si estamos editando un perfil existente, permitimos que sea vacío
                  if (vm.isEditingMode) return null; 

                  // 2. Si es un usuario nuevo, aplicamos las validaciones de seguridad
                  if (value == null || value.isEmpty) {
                    return 'La contraseña es obligatoria para nuevos usuarios';
                  }
                  if (value.length < 6) {
                    return 'Debe tener al menos 6 caracteres';
                  }
                    return null;
                },
              ),
              const SizedBox(height: 16),

              

              // DROPDOWN CARGO
              DropdownButtonFormField<String>(
                key: ValueKey('cargo_$_selectedCargo'), // Forza reconstrucción para limpiar errores "fantasma"
                initialValue: _selectedCargo, // Reemplaza 'value' (deprecado)
                decoration: const InputDecoration(
                  labelText: 'Cargo',
                  border: OutlineInputBorder(),
                ),
                items: _cargos.map((cargo) {
                  return DropdownMenuItem(value: cargo, child: Text(cargo));
                }).toList(),
                onChanged: (value) => setState(() => _selectedCargo = value),
                validator: (value) => value == null ? 'Selecciona un cargo' : null,
              ),
              const SizedBox(height: 16),

              // DROPDOWN ROL
              DropdownButtonFormField<String>(
                key: ValueKey('rol_$_selectedRol'), // Forza reconstrucción para limpiar errores "fantasma"
                initialValue: _selectedRol, // Reemplaza 'value' (deprecado)
                decoration: const InputDecoration(
                  labelText: 'Rol en el sistema',
                  border: OutlineInputBorder(),
                ),
                items: _roles.map((rol) {
                  return DropdownMenuItem(value: rol, child: Text(rol));
                }).toList(),
                onChanged: (value) => setState(() => _selectedRol = value),
                validator: (value) => value == null ? 'Selecciona un rol' : null,
              ),

              const SizedBox(height: 40),

              // BOTONES DE ACCIÓN
              if (vm.isEditingMode)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: vm.isLoading ? null : () => _onSave(vm),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Text('Guardar', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.delete_forever, color: Colors.red),
                        label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                        ),
                        onPressed: vm.isLoading ? null : () => _onDelete(vm),
                      ),
                    ),
                  ],
                )
              else
                ElevatedButton(
                  onPressed: vm.isLoading ? null : () => _onSave(vm),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Text('Registrar Perfil', style: TextStyle(fontSize: 16)),
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // BOTÓN CERRAR SESIÓN
              TextButton.icon(
                icon: const Icon(Icons.logout, color: Colors.grey),
                label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.grey, fontSize: 16)),
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
