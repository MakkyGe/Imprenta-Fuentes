import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';

class AuthFirebaseDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mapa temporal de roles por RUT mientras no hay Firestore
  static const Map<String, String> _rutRoles = {
    '12345678-9': 'Administrador',
    '11111111-1': 'Jefe',
    '22222222-2': 'Operario',
  };

  String _rutToEmail(String rut) => '$rut@imprentafuentes.cl';

  Future<UserEntity> authenticate(String rut, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: _rutToEmail(rut),
        password: password,
      );

      final user = credential.user!;
      final role = user.displayName ?? _rutRoles[rut] ?? 'Operario';

      return UserEntity(
        id: user.uid,
        rut: rut,
        password: '',
        role: role,
        isActive: true,
        
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseError(e.code));
    }
  }

  Future<void> register(String rut, String password, String role) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _rutToEmail(rut),
        password: password,
      );
      await credential.user!.updateDisplayName(role);
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseError(e.code));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _mapFirebaseError(String code) => switch (code) {
        'user-not-found' => 'RUT no registrado en el sistema.',
        'wrong-password' => 'Contraseña incorrecta.',
        'invalid-credential' => 'Credenciales incorrectas.',
        'too-many-requests' => 'Demasiados intentos. Intenta más tarde.',
        'user-disabled' => 'Usuario deshabilitado.',
        _ => 'Error de autenticación. Intenta de nuevo.',
      };
}