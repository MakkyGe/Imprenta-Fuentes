import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_firebase_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthFirebaseDatasource datasource;
  AuthRepositoryImpl(this.datasource);

  @override
  Future<UserEntity> login(String rut, String password) {
    return datasource.authenticate(rut, password);
  }
}