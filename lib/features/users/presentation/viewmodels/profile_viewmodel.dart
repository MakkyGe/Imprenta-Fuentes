import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/get_my_profile_usecase.dart';

class ProfileViewModel extends ChangeNotifier {
  final GetMyProfileUseCase getMyProfileUseCase;

  ProfileViewModel({required this.getMyProfileUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserProfile? _myProfile;
  UserProfile? get myProfile => _myProfile;

  Future<void> fetchMyProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profile = await getMyProfileUseCase.execute();
      
      if (profile == null) {
        _errorMessage = 'No se encontró tu perfil de usuario en la base de datos.';
      } else {
        _myProfile = profile;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _myProfile = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
