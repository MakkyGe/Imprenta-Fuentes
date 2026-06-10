import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String rut, String password);
  Future<void> sendPasswordResetEmail(String email);
  Future<UserEntity?> getCurrentUser();
  Future<void> logout();
}