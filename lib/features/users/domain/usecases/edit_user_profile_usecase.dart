import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

class EditUserProfileUseCase {
  final UserProfileRepository repository;

  EditUserProfileUseCase(this.repository);

  Future<void> execute(UserProfile userProfile, String adminRut) async {
    if (userProfile.rut.trim().isEmpty) {
      throw Exception('El RUT del usuario a editar es obligatorio.');
    }
    
    return await repository.editUserProfile(userProfile, adminRut);
  }
}