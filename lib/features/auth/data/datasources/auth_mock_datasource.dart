import 'package:imprenta_fuentes/features/users/data/datasource/user_profile_mock_datasource.dart';
import '../dtos/user_dto.dart';
import '../../../users/data/dtos/user_profile_dto.dart'; 

class AuthMockDatasource {
  
  final UserProfileMockDatasource _userProfileDatasource = UserProfileMockDatasource();

  
  final Map<String, Map<String, dynamic>> _loginAttempts = {};

 
  static DateTime? _systemBlockedUntil;

  
  String _normalizeRut(String rut) {
    return rut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
  }

  Future<UserDto> authenticate(String rut, String password) async {
    await Future.delayed(const Duration(seconds: 1)); 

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
        
        _systemBlockedUntil = null;
      }
    }
    
    
    _loginAttempts.putIfAbsent(normalizedInputRut, () => {'intentos': 0, 'bloqueoHasta': null});
    final userRecord = _loginAttempts[normalizedInputRut]!;

    if (userRecord['bloqueoHasta'] != null) {
      final difference = (userRecord['bloqueoHasta'] as DateTime).difference(now);
      if (difference.inSeconds > 0) {
        final remainingMinutes = difference.inMinutes + 1;
        throw Exception('Usuario bloqueado. Intenta de nuevo en $remainingMinutes minutos.');
      } else {
        
        userRecord['intentos'] = 0;
        userRecord['bloqueoHasta'] = null;
      }
    }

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
      
      _registerFailedAttempt(userRecord, now);
      throw Exception('Credenciales incorrectas. Intento ${userRecord['intentos']} de 5.');
    }

 
    final realPassword = matchProfile.password; 
    
    if (password != realPassword) {
      
      _registerFailedAttempt(userRecord, now);
      throw Exception('Credenciales incorrectas. Intento ${userRecord['intentos']} de 5.');
    }
    
    
    userRecord['intentos'] = 0;
    userRecord['bloqueoHasta'] = null;
    
    
    return UserDto(
      id: matchProfile.rut,
      rut: matchProfile.rut,
      nombre: matchProfile.nombre,
      password: realPassword,
      role: matchProfile.rol,
      isActive: matchProfile.isActive,
    );
  }

  
  void _registerFailedAttempt(Map<String, dynamic> userRecord, DateTime now) {
    userRecord['intentos']++;

    if (userRecord['intentos'] >= 5) {
      final lockDuration = now.add(const Duration(minutes: 15));
      userRecord['bloqueoHasta'] = lockDuration;
      
      
      _systemBlockedUntil = lockDuration;
      
      throw Exception('Demasiados intentos fallidos. Sistema bloqueado por 15 minutos.');
    }
  }
}