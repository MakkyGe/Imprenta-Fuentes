import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';

class GetUsersProfileUseCase {
  final UserProfileRepository repository;

  GetUsersProfileUseCase(this.repository);

  Future<List<UserProfile>> execute() async {
    return await repository.getUsersProfile();
  }
}