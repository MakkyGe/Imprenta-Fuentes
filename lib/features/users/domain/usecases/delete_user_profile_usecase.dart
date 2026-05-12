import '../repositories/user_profile_repository.dart';

class DeleteUserProfileUseCase {
  final UserProfileRepository repository;

  DeleteUserProfileUseCase(this.repository);

  Future<void> execute(String rut, String adminRut) async {
    if (rut == adminRut) {
      throw Exception('No puedes eliminar lógicamente tu propia cuenta de administrador en sesión.');
    }
    
    return await repository.deleteUserProfile(rut, adminRut);
  }
}