import 'package:firebase_auth/firebase_auth.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';

class GetMyProfileUseCase {
  final UserProfileRepository repository;
  final FirebaseAuth _auth;

  GetMyProfileUseCase(this.repository, {FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  Future<UserProfile?> execute() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No hay ninguna sesión activa en Firebase Auth.');
    }

    final email = user.email;
    if (email == null || !email.contains('@')) {
      throw Exception('El usuario activo no tiene un formato de correo válido.');
    }

    // Extraemos el RUT del correo sintético (ej: 12345678-9@imprentafuentes.cl)
    final rut = email.split('@').first;

    // Realizamos la consulta única al documento usando el RUT extraído
    return await repository.getProfileByRut(rut);
  }
}
