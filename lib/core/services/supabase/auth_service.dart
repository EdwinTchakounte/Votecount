import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_client_service.dart';

class AuthService {
  final SupabaseClient _client = SupabaseClientService.client;

  /// Inscription
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Connexion
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Déconnexion
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Utilisateur authentifié courant
  User? get currentUser => _client.auth.currentUser;

  /// Stream d'écoute de l'état d'auth
  Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;
}
