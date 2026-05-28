import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:imprenta_fuentes/core/utils/rut_validator.dart';
import '../../domain/entities/user_profile.dart';
import '../viewmodels/users_viewmodel.dart';

class UserFormPage extends StatefulWidget {
  final UserProfile? user;
  final String adminRut;

  const UserFormPage({
    super.key,
    this.user,
    required this.adminRut,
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
  bool _obscurePassword = true;

  // Lista de cargos homologada con tu base de datos Firebase (4 cargos aprobados)
  final List<String> _cargos = [
    'Administrador',
    'Jefe',
    'Jefe de Producción',
    'Operario',
  ];

  // Lista de roles homologada para evitar errores de mapeo (pantalla roja)
  final List<String> _roles = [
    'Administrador',
    'Jefe',
    'Operario',
  ];

  @override
  void initState() {
    super.initState();
    _nombreController.addListener(() {
      if (mounted) setState(() {});
    });

    if (widget.user != null) {
      _rutController.text = widget.user!.rut;
      _nombreController.text = widget.user!.nombre;
      _correoController.text = widget.user!.correo;
      _sueldoController.text = widget.user!.sueldoBase.toStringAsFixed(0);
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
        sueldoBase: double.tryParse(_sueldoController.text) ?? 0.0,
        password: _passwordController.text.trim(),
        creadoPorUserId: widget.adminRut,
        fechaCreacion: widget.user?.fechaCreacion ?? DateTime.now(),
        isActive: widget.user?.isActive ?? true,
      );

      String? error;

      if (widget.user == null) {
        error = await usersVm.createUser(nuevoUsuario, _passwordController.text, widget.adminRut);
      } else {
        error = await usersVm.editUser(nuevoUsuario, widget.adminRut);
      }

      if (!mounted) return;

      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 10),
                Text(
                  widget.user == null
                      ? '¡Usuario creado con éxito!'
                      : '¡Perfil actualizado con éxito!',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFD32F2F),
            content: Text('Error al procesar: $error'),
          ),
        );
      }
    }
  }

  Color _roleColor(String role) => switch (role) {
        'Administrador' => const Color(0xFF0056B3),
        'Jefe' => const Color(0xFF7C3AED),
        'Operario' => const Color(0xFF059669),
        _ => const Color(0xFF6B7280),
      };

  InputDecoration _inputStyle({
    required String labelText,
    required IconData prefixIcon,
    String? helperText,
  }) {
    return InputDecoration(
      labelText: labelText,
      helperText: helperText,
      helperStyle: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      prefixIcon: Icon(prefixIcon, color: const Color(0xFF9CA3AF), size: 20),
      labelStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
      floatingLabelStyle: const TextStyle(color: Color(0xFF0056B3)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0056B3), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD32F2F)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersVm = Provider.of<UsersViewModel>(context);
    final colors = Theme.of(context).colorScheme;

    // Reactivo para la cabecera
    final initial = _nombreController.text.trim().isNotEmpty
        ? _nombreController.text.trim()[0].toUpperCase()
        : '?';
    final roleColor = _selectedRol != null ? _roleColor(_selectedRol!) : const Color(0xFF0056B3);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.user == null ? 'Registrar Usuario' : 'Editar Perfil',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            Text(
              widget.user == null ? 'Crear un nuevo perfil de trabajador' : 'Modificar datos del trabajador',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(
              widget.user == null ? Icons.person_add_outlined : Icons.edit_outlined,
              color: colors.primary,
              size: 26,
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // CARD 1: Ficha de Vista Previa (Cabecera dinámica)
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: roleColor.withValues(alpha: 0.1),
                              child: Text(
                                initial,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: roleColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _nombreController.text.trim().isNotEmpty
                                        ? _nombreController.text.trim()
                                        : 'Nuevo Trabajador',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _selectedCargo ?? 'Cargo no asignado',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF4B5563),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // CARD 2: Datos Personales
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.person_outline, color: Color(0xFF0056B3), size: 20),
                                SizedBox(width: 10),
                                Text(
                                  'Datos Personales',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24, color: Color(0xFFE5E7EB)),
                            
                            TextFormField(
                              controller: _rutController,
                              enabled: widget.user == null, // Bloqueado si estamos editando
                              decoration: _inputStyle(
                                labelText: 'RUT *',
                                prefixIcon: Icons.badge_outlined,
                                helperText: 'Ej: 12345678-K o 12.345.678-9',
                              ),
                              validator: RutValidator.validate,
                            ),
                            const SizedBox(height: 20),
                            
                            TextFormField(
                              controller: _nombreController,
                              decoration: _inputStyle(
                                labelText: 'Nombre Completo *',
                                prefixIcon: Icons.person_outline,
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'El nombre es obligatorio' : null,
                            ),
                            const SizedBox(height: 20),
                            
                            TextFormField(
                              controller: _correoController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: _inputStyle(
                                labelText: 'Correo Electrónico *',
                                prefixIcon: Icons.email_outlined,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'El correo es obligatorio';
                                if (!v.contains('@') || !v.contains('.')) return 'Ingrese un correo válido';
                                return null;
                              },
                            ),
                            if (widget.user == null) ...[
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: _inputStyle(
                                  labelText: 'Contraseña *',
                                  prefixIcon: Icons.lock_outline_rounded,
                                  helperText: 'Mínimo 8 caracteres, una mayúscula y un número',
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      color: const Color(0xFF9CA3AF),
                                      size: 20,
                                    ),
                                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'La contraseña es obligatoria';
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
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // CARD 3: Contrato y Seguridad
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.work_outline_rounded, color: Color(0xFF0056B3), size: 20),
                                SizedBox(width: 10),
                                Text(
                                  'Cargo y Seguridad',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24, color: Color(0xFFE5E7EB)),

                            DropdownButtonFormField<String>(
                              initialValue: _selectedCargo,
                              decoration: _inputStyle(
                                labelText: 'Cargo *',
                                prefixIcon: Icons.work_outline_rounded,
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
                              validator: (v) => v == null ? 'Seleccione un cargo' : null,
                            ),
                            const SizedBox(height: 20),
                            
                            DropdownButtonFormField<String>(
                              initialValue: _selectedRol,
                              decoration: _inputStyle(
                                labelText: 'Rol en el Sistema *',
                                prefixIcon: Icons.admin_panel_settings_outlined,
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
                              validator: (v) => v == null ? 'Seleccione un rol' : null,
                            ),
                            const SizedBox(height: 20),
                            
                            TextFormField(
                              controller: _sueldoController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: _inputStyle(
                                labelText: 'Sueldo Base (\$) *',
                                prefixIcon: Icons.payments_outlined,
                                helperText: 'Sueldo base expresado en pesos chilenos (mínimo \$500.000)',
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'El sueldo base es obligatorio';
                                final sueldo = double.tryParse(v);
                                if (sueldo == null || sueldo <= 0) return 'Ingrese un sueldo válido';
                                if (sueldo < 500000) return 'Sueldo menor al mínimo legal (\$500.000)';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: usersVm.isLoading ? null : _guardar,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0056B3),
                  disabledBackgroundColor: const Color(0xFF9CA3AF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: usersVm.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_outlined, size: 20),
                label: Text(
                  usersVm.isLoading ? 'Guardando...' : 'Guardar Perfil',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}