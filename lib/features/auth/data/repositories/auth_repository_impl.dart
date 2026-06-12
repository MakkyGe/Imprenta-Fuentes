import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_firebase_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthFirebaseDatasource datasource;
  AuthRepositoryImpl({required this.datasource});

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    return await datasource.sendPasswordResetEmail(email);
  }

  @override
  Future<UserEntity> login(String rut, String password) async {
    // Llama al datasource el cual ahora normaliza de manera inteligente el RUT
    final user = await datasource.authenticate(rut, password);
    return user;
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    return await datasource.getCurrentUser();
  }

  @override
  Future<void> logout() async {
    await datasource.signOut();
  }
}