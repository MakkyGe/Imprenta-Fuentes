import '../entities/user_profile.dart';

abstract class UserProfileRepository {
  
  Future<List<UserProfile>> getUsersProfile();

  
  Future<void> createUserProfile(
    UserProfile userProfile,
    String adminRut,
  );

  
  Future<void> editUserProfile(
    UserProfile userProfile,
    String adminRut,
  );

  
  Future<void> deactivateUserProfile(
    String rut,
    String adminRut,
  );

  
  Future<void> deleteUserProfile(
    String rut,
    String adminRut,
  );

  
  Future<UserProfile?> getProfileByRut(String rut);
  Future<UserProfile?> getProfileByEmail(String email);
  Future<int> getActiveAdminsCount();
  
  
  Future<bool> profileExists(String rut);
  Future<void> updateUserAvailability(String rut, bool isAvailable);
}