import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';



class CreateUserProfileUseCase {
  final UserProfileRepository repository;

  CreateUserProfileUseCase(this.repository);

  /// Ejecuta la creación del perfil en la base de datos real de Firebase.
  /// [adminRut] actúa como la estampa de auditoría de quién creó el registro.
  Future<void> execute(UserProfile userProfile, String adminRut) async {
    // 1. Validaciones básicas
    if (userProfile.nombre.trim().isEmpty) {
      throw Exception('El nombre del usuario no puede estar vacío.');
    }
    if (userProfile.rut.trim().isEmpty) {
      throw Exception('El RUT del usuario es obligatorio.');
    }

    // 2. Validación de duplicados
    final exists = await repository.profileExists(userProfile.rut);
    if (exists) {
      throw Exception('Este RUT ya está registrado');
    }

    // 3. Inicializamos la app temporal para Auth
    FirebaseApp tempApp = await Firebase.initializeApp(
      name: 'TemporaryRegisterApp',
      options: Firebase.app().options,
    );

    try {
      // 4. Creamos el usuario en Authentication
      // Usamos el RUT como contraseña inicial por defecto para que el trabajador pueda entrar la primera vez
      UserCredential credential = await FirebaseAuth.instanceFor(app: tempApp)
          .createUserWithEmailAndPassword(
        email: userProfile.correo, 
        password: userProfile.rut, 
      );

      final String? newUid = credential.user?.uid;

      if (newUid != null) {
        // 5. Guardamos en Firestore
        await repository.saveProfile(userProfile); 
      }
    } catch (e) {
      throw Exception('Error al crear usuario: $e');
    } finally {
      // 6. Limpiamos la app temporal
      await tempApp.delete();
    }
  }
}