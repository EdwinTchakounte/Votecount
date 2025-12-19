import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/user_remote_datasource.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import 'auth_provider.dart';

final userRemoteDatasourceProvider =
    Provider<UserRemoteDatasource>((ref) {
  return UserRemoteDatasourceImpl();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final remote = ref.read(userRemoteDatasourceProvider);
  return UserRepositoryImpl(remote);
});

final currentUserProfileProvider =
    FutureProvider<UserEntity?>((ref) async {
  final authUser = ref.watch(currentUserProvider);
  if (authUser == null) return null;

  final repo = ref.read(userRepositoryProvider);
  return repo.getCurrentUserProfile(authUser.id);
});
