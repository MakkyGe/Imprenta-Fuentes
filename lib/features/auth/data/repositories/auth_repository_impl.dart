import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_firebase_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthFirebaseDatasource datasource;
  AuthRepositoryImpl(this.datasource);

  @override
  Future<UserEntity> login(String rut, String password) async {
    // Obtenemos el DTO desde el mock data source
    final userDto = await datasource.authenticate(rut, password);

    // Lo convertimos y retornamos como la Entidad requerida
    return userDto.toDomain();
  }
}