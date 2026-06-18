import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<void> sendPasswordResetEmail(String email);
  Future<UserEntity> login(String email, String password);
  Future<UserEntity?> getCurrentUser();
  Future<void> logout();
}