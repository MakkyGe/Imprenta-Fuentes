import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateUserProfileUseCase {
  final UserProfileRepository repository;

  CreateUserProfileUseCase(this.repository);

  
  
  Future<void> execute(UserProfile userProfile, String password, String adminRut) async {
    
    if (userProfile.nombre.trim().isEmpty) {
      throw Exception('El nombre del usuario no puede estar vacío.');
    }
    if (userProfile.rut.trim().isEmpty) {
      throw Exception('El RUT del usuario es obligatorio.');
    }

    
    final exists = await repository.profileExists(userProfile.rut);
    if (exists) {
      throw Exception('Este RUT ya está registrado');
    }

    
    FirebaseApp tempApp = await Firebase.initializeApp(
      name: 'TemporaryRegisterApp',
      options: Firebase.app().options,
    );

    try {
      String emailAuth = userProfile.correo.trim().toLowerCase();
      
      UserCredential credential = await FirebaseAuth.instanceFor(app: tempApp)
          .createUserWithEmailAndPassword(
        email: emailAuth,
        password: password, 
      );

      final String? newUid = credential.user?.uid;

      if (newUid != null) {
        final profileWithUid = UserProfile(
          id: newUid, 
          rut: userProfile.rut,
          nombre: userProfile.nombre,
          correo: userProfile.correo,
          cargo: userProfile.cargo,
          rol: userProfile.rol,
          sueldoBase: userProfile.sueldoBase,
          isActive: userProfile.isActive,
          isDeleted: userProfile.isDeleted,
          fechaCreacion: userProfile.fechaCreacion,
          creadoPorUserId: userProfile.creadoPorUserId,
          password: userProfile.password,
        );

        await repository.createUserProfile(profileWithUid, adminRut); 
      }
    } catch (e) {
      throw Exception('Error al crear usuario: $e');
    } finally {
      
      await tempApp.delete();
    }
  }
}