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

    // 1. Extraemos el UID de la sesión activa de Firebase Auth
    final uid = user.uid;
    if (uid.isEmpty) {
      throw Exception('El UID de la sesión activa es inválido.');
    }

    // 2. Derivamos el RUT desde el correo sintético (ej: 12345678-9@imprentafuentes.cl)
    final email = user.email;
    if (email == null || !email.contains('@')) {
      throw Exception('El usuario con UID $uid no tiene un formato de correo válido.');
    }
    final rawRut = email.split('@').first;

    // 3. Normalizamos el RUT para que coincida con el formato almacenado en Firestore (con guión)
    final clean = rawRut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
    if (clean.length < 2) {
      return await repository.getProfileByRut(clean);
    }
    final body = clean.substring(0, clean.length - 1);
    final dv = clean.substring(clean.length - 1);
    final rut = '$body-$dv';

    // 4. Consultamos el documento en Firestore usando el RUT como ID del documento
    return await repository.getProfileByRut(rut);
  }
}
