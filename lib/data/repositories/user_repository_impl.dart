import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/remote/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDatasource remoteDatasource;

  UserRepositoryImpl(this.remoteDatasource);

  @override
  Future<UserEntity?> getCurrentUserProfile(String userId) {
    return remoteDatasource.getCurrentUserProfile(userId);
  }

  @override
  Future<void> createUserProfile(UserEntity user) async {
    final model = UserModel(
      id: user.id,
      nom: user.nom,
      prenom: user.prenom,
      userType: user.userType,
      etablissementId: user.etablissementId,
      filiereId: user.filiereId,
      niveauId: user.niveauId,
    );

    await remoteDatasource.createUserProfile(model);
  }

  @override
  Future<void> updateUserProfile(UserEntity user) async {
    final model = UserModel(
      id: user.id,
      nom: user.nom,
      prenom: user.prenom,
      userType: user.userType,
      etablissementId: user.etablissementId,
      filiereId: user.filiereId,
      niveauId: user.niveauId,
    );

    await remoteDatasource.updateUserProfile(model);
  }
}
