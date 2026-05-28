import '../dtos/user_profile_dto.dart';
import 'package:flutter/foundation.dart'; 

class UserProfileMockDatasource {
 
  static final UserProfileMockDatasource _instance = UserProfileMockDatasource._internal();

  // Al usar el constructor normal "UserProfileMockDatasource()", Dart retornará siempre la misma instancia
  factory UserProfileMockDatasource() {
    return _instance;
  }
  // Constructor privado interno: Aquí cargamos los usuarios semilla con fechas como String y contraseñas reales
  UserProfileMockDatasource._internal() {
    _usersDb.addAll([
      UserProfileDto(
        rut: '12.345.678-9',
        nombre: 'Administrador Inicial',
        correo: 'admin@imprentafuentes.cl',
        cargo: 'Administrador',
        rol: 'Administrador',
        sueldoBase: 1200000.0,
        isActive: true,
        isDeleted: false,
        fechaCreacion: DateTime.now().toIso8601String(),
        creadoPorUserId: 'SISTEMA',
        password: 'admin123', 
      ),
      UserProfileDto(
        rut: '11.111.111-1',
        nombre: 'Jefe de Operaciones',
        correo: 'jefe@imprentafuentes.cl',
        cargo: 'Jefe',
        rol: 'Jefe',
        sueldoBase: 850000.0,
        isActive: true,
        isDeleted: false,
        fechaCreacion: DateTime.now().toIso8601String(),
        creadoPorUserId: 'SISTEMA',
        password: 'jefe123', 
      ),
      UserProfileDto(
        rut: '22.222.222-2',
        nombre: 'Operario Técnico',
        correo: 'operario@imprentafuentes.cl',
        cargo: 'Operario',
        rol: 'Operario',
        sueldoBase: 550000.0,
        isActive: true,
        isDeleted: false,
        fechaCreacion: DateTime.now().toIso8601String(), 
        creadoPorUserId: 'SISTEMA',
        password: 'operario123', 
      ),
    ]);
  }

  // Esta lista ahora es única a nivel global y arranca con nuestros 3 usuarios semilla
  final List<UserProfileDto> _usersDb = [];

  // Cargos y roles definidos de acuerdo a las reglas de negocio
  final Set<String> _validCargos = {'Administrador', 'Jefe', 'Operario'};
  final Set<String> _validRoles = {'Administrador', 'Jefe', 'Operario'};

  // Función auxiliar privada para normalizar el RUT (elimina puntos, guiones y espacios)
  String _normalizeRut(String rut) {
    return rut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
  }

  Future<List<UserProfileDto>> getAllUsers() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Filtramos para retornar solo aquellos que NO estén eliminados lógicamente
    return _usersDb.where((user) => !user.isDeleted).toList();
  }

  Future<UserProfileDto?> getUserByRut(String rut) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      final targetRut = _normalizeRut(rut);
      return _usersDb.firstWhere(
        (user) => _normalizeRut(user.rut) == targetRut,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserProfileDto userDto) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // Validar cargos y roles preexistentes antes de persistir
    if (!_validCargos.contains(userDto.cargo)) {
      throw Exception('El cargo "${userDto.cargo}" no está registrado en el sistema.');
    }
    if (!_validRoles.contains(userDto.rol)) {
      throw Exception('El rol "${userDto.rol}" no es un rol de seguridad válido.');
    }

    // Normalizamos el RUT que queremos guardar para compararlo limpiamente
    final newRutNormalized = _normalizeRut(userDto.rut);

    // Buscar si ya existe el índice usando la comparación normalizada
    final index = _usersDb.indexWhere(
      (u) => _normalizeRut(u.rut) == newRutNormalized,
    );

    // Formato de Fecha y Hora local para la terminal
    final String timestamp = DateTime.now().toLocal().toString();

    if (index >= 0) {
      if (userDto.isDeleted) {
        debugPrint('\n🔴 [AUDIT LOG - DELETE] $timestamp');
        debugPrint('   - Acción: ELIMINACIÓN LÓGICA (isDeleted = true)');
        debugPrint('   - RUT Afectado: ${userDto.rut}');
        debugPrint('   - Nombre: ${userDto.nombre}');
        debugPrint('   - Ejecutado por Admin: ${userDto.modificadoPorUserId ?? "SISTEMA"}');
      } else if (!userDto.isActive) {
        debugPrint('\n🟡 [AUDIT LOG - DEACTIVATE] $timestamp');
        debugPrint('   - Acción: DESACTIVACIÓN DE CUENTA (isActive = false)');
        debugPrint('   - RUT Afectado: ${userDto.rut}');
        debugPrint('   - Nombre: ${userDto.nombre}');
        debugPrint('   - Ejecutado por Admin: ${userDto.modificadoPorUserId ?? "SISTEMA"}');
      } else {
        debugPrint('\n🟡 [AUDIT LOG - UPDATE] $timestamp');
        debugPrint('   - Acción: MODIFICACIÓN DE DATOS');
        debugPrint('   - RUT Modificado: ${userDto.rut}');
        debugPrint('   - Nombre: ${userDto.nombre}');
        debugPrint('   - Cargo/Rol: ${userDto.cargo} / ${userDto.rol}');
        debugPrint('   - Ejecutado por Admin: ${userDto.modificadoPorUserId ?? "SISTEMA"}');
      }

      _usersDb[index] = userDto;
    } else {
      debugPrint('\n🟢 [AUDIT LOG - CREATE] $timestamp');
      debugPrint('   - Acción: CREACIÓN DE NUEVO USUARIO');
      debugPrint('   - RUT Creado: ${userDto.rut}');
      debugPrint('   - Nombre: ${userDto.nombre}');
      debugPrint('   - Cargo/Rol Asignado: ${userDto.cargo} / ${userDto.rol}');
      debugPrint('   - Creado por Admin: ${userDto.creadoPorUserId}');

      final exists = _usersDb.any(
        (u) => _normalizeRut(u.rut) == newRutNormalized,
      );

      if (exists) {
        throw Exception('El RUT ${userDto.rut} ya se encuentra registrado.');
      }
      _usersDb.add(userDto);
    }
  }
}