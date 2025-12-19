import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user_entity.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';

class ProfileController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Rien à charger au build
  }

  Future<void> createProfile({
    required String nom,
    required String prenom,
    required String userType,
    required String etablissementId,
    String? filiereId,
    String? niveauId,
  }) async {
    state = const AsyncLoading();

    try {
      final authUser = ref.read(currentUserProvider);
      if (authUser == null) {
        throw Exception('Utilisateur non authentifié');
      }

      final user = UserEntity(
        id: authUser.id,
        nom: nom,
        prenom: prenom,
        userType: userType,
        etablissementId: etablissementId,
        filiereId: filiereId,
        niveauId: niveauId,
      );

      await ref.read(userRepositoryProvider).createUserProfile(user);

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, void>(
  ProfileController.new,
);
