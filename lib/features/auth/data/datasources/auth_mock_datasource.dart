import 'package:imprenta_fuentes/features/users/data/datasource/user_profile_mock_datasource.dart';
import '../dtos/user_dto.dart';
import '../../../users/data/dtos/user_profile_dto.dart'; // Asegura importar el DTO del usuario

class AuthMockDatasource {
  // Conectamos con el Singleton unificado de Perfiles de Usuario
  final UserProfileMockDatasource _userProfileDatasource = UserProfileMockDatasource();

  // Registro de intentos: { rut: {intentos: int, bloqueoHasta: DateTime?} }
  final Map<String, Map<String, dynamic>> _loginAttempts = {};

 
  static DateTime? _systemBlockedUntil;

  // Función interna para estandarizar formatos de RUT en comparaciones
  String _normalizeRut(String rut) {
    return rut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
  }

  Future<UserDto> authenticate(String rut, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulación de retraso de red

    final now = DateTime.now();
    final normalizedInputRut = _normalizeRut(rut);

    if (_systemBlockedUntil != null) {
      final systemDifference = _systemBlockedUntil!.difference(now);
      if (systemDifference.inSeconds > 0) {
        final remainingMinutes = systemDifference.inMinutes + 1;
        throw Exception(
          'Sistema bloqueado temporalmente. Intenta de nuevo en $remainingMinutes minutos.'
        );
      } else {
        // Expiró el tiempo de bloqueo global
        _systemBlockedUntil = null;
      }
    }
    
    // Inicializar el registro de intentos para el RUT si no existe
    _loginAttempts.putIfAbsent(normalizedInputRut, () => {'intentos': 0, 'bloqueoHasta': null});
    final userRecord = _loginAttempts[normalizedInputRut]!;

    if (userRecord['bloqueoHasta'] != null) {
      final difference = (userRecord['bloqueoHasta'] as DateTime).difference(now);
      if (difference.inSeconds > 0) {
        final remainingMinutes = difference.inMinutes + 1;
        throw Exception('Usuario bloqueado. Intenta de nuevo en $remainingMinutes minutos.');
      } else {
        // Expiró el tiempo de bloqueo del usuario, reiniciamos estado
        userRecord['intentos'] = 0;
        userRecord['bloqueoHasta'] = null;
      }
    }

    // --- CARGAR USUARIOS DESDE EL SINGLETON DE PERFILES ---
    final allProfiles = await _userProfileDatasource.getAllUsers();

    UserProfileDto? matchProfile;
    try {
      matchProfile = allProfiles.firstWhere(
        (u) => _normalizeRut(u.rut) == normalizedInputRut,
      );
    } catch (_) {
      matchProfile = null;
    }

    if (matchProfile == null) {
      // El RUT no existe. Incrementamos intentos sobre esta entrada para evitar ataques de fuerza bruta
      _registerFailedAttempt(userRecord, now);
      throw Exception('Credenciales incorrectas. Intento ${userRecord['intentos']} de 5.');
    }

 
    final realPassword = matchProfile.password; // Extraemos la clave real de su perfil
    
    if (password != realPassword) {
      // La contraseña es incorrecta. Registramos el fallo y lanzamos el error
      _registerFailedAttempt(userRecord, now);
      throw Exception('Credenciales incorrectas. Intento ${userRecord['intentos']} de 5.');
    }
    
    // Si llegó aquí, las credenciales son válidas: Reseteamos los intentos del RUT
    userRecord['intentos'] = 0;
    userRecord['bloqueoHasta'] = null;
    
    // Retornamos el DTO de autenticación a partir del perfil real del Singleton
    return UserDto(
      id: matchProfile.rut,
      rut: matchProfile.rut,
      nombre: matchProfile.nombre,
      password: realPassword,
      role: matchProfile.rol,
      isActive: matchProfile.isActive,
    );
  }

  // Método auxiliar para registrar intentos fallidos y gatillar bloqueos
  void _registerFailedAttempt(Map<String, dynamic> userRecord, DateTime now) {
    userRecord['intentos']++;

    if (userRecord['intentos'] >= 5) {
      final lockDuration = now.add(const Duration(minutes: 15));
      userRecord['bloqueoHasta'] = lockDuration;
      
      // Aplicamos el bloqueo a nivel global (afecta a todos los usuarios en el dispositivo)
      _systemBlockedUntil = lockDuration;
      
      throw Exception('Demasiados intentos fallidos. Sistema bloqueado por 15 minutos.');
    }
  }
}