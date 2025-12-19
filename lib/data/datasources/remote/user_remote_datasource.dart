import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:votecount/core/services/supabase/supabase_client_service.dart';

import '../../models/user_model.dart';

abstract class UserRemoteDatasource {
  Future<UserModel?> getCurrentUserProfile(String userId);
  Future<void> createUserProfile(UserModel user);
  Future<void> updateUserProfile(UserModel user);
}

class UserRemoteDatasourceImpl implements UserRemoteDatasource {
  final SupabaseClient _client = SupabaseClientService.client;

  @override
  Future<UserModel?> getCurrentUserProfile(String userId) async {
    final response = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromMap(response);
  }

  @override
  Future<void> createUserProfile(UserModel user) async {
    await _client.from('users').insert(user.toMap());
  }

  @override
  Future<void> updateUserProfile(UserModel user) async {
    await _client
        .from('users')
        .update(user.toMap())
        .eq('id', user.id);
  }
}
