import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<UserEntity?> getCurrentUserProfile(String userId);
  Future<void> createUserProfile(UserEntity user);
  Future<void> updateUserProfile(UserEntity user);
}
