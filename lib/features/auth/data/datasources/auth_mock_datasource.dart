import '../../domain/entities/user_entity.dart';

class AuthMockDatasource {
  // Usuarios simulados (Regla E y F)
  final List<UserEntity> _mockUsers = [
    UserEntity(id: '1', rut: '12345678-9', password: 'password123', role: 'Administrador'),
    UserEntity(id: '2', rut: '11111111-1', password: 'password123', role: 'Jefe'),
    UserEntity(id: '3', rut: '22222222-2', password: 'password123', role: 'Operario'),
  ];

  // Registro de intentos: { rut: {intentos: int, bloqueoHasta: DateTime?} }
  final Map<String, Map<String, dynamic>> _loginAttempts = {};

  Future<UserEntity> authenticate(String rut, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simular red

    final now = DateTime.now();
    
    // Inicializar registro si no existe
    _loginAttempts.putIfAbsent(rut, () => {'intentos': 0, 'bloqueoHasta': null});
    
    final userRecord = _loginAttempts[rut]!;

    // Verificar si está bloqueado (Regla C)
    if (userRecord['bloqueoHasta'] != null) {
      final difference = userRecord['bloqueoHasta'].difference(now) as Duration;
      if (difference.inMinutes > 0) {
        throw Exception('Usuario bloqueado. Intenta de nuevo en ${difference.inMinutes} minutos.');
      } else {
        // Resetear después de que pase el tiempo de bloqueo
        userRecord['intentos'] = 0;
        userRecord['bloqueoHasta'] = null;
      }
    }

    try {
      final user = _mockUsers.firstWhere(
        (u) => u.rut == rut && u.password == password,
      );
      
      // Login exitoso: Resetear intentos
      userRecord['intentos'] = 0;
      return user;
      
    } catch (e) {
      // Login fallido: Incrementar contador
      userRecord['intentos']++;

      if (userRecord['intentos'] >= 5) {
        userRecord['bloqueoHasta'] = now.add(const Duration(minutes: 15));
        throw Exception('Demasiados intentos fallidos. Bloqueado por 15 minutos.');
      }
      
      throw Exception('Credenciales incorrectas. Intento ${userRecord['intentos']} de 5.');
    }
  }
}