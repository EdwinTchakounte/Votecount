import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:votecount/core/services/supabase/auth_service.dart';



/// Provider du service
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

/// StreamProvider de l'état d'authentification
final authStateProvider = StreamProvider<AuthState>((ref) {
  final authService = ref.read(authServiceProvider);
  return authService.authStateChanges;
});

/// Provider de l'utilisateur connecté
final currentUserProvider = Provider<User?>((ref) {
  final authService = ref.read(authServiceProvider);
  return authService.currentUser;
});
