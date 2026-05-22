import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:visit_app/data/services/supabase_service.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final SupabaseService _supabaseService = SupabaseService.instance;

  User? get currentUser => _supabaseService.currentUser;
  bool get isAuthenticated => _supabaseService.isAuthenticated;

  Stream<AuthState> get authStateChanges =>
      _supabaseService.requireClient().auth.onAuthStateChange;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _supabaseService.requireClient().auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    await _supabaseService.requireClient().auth.signUp(
      email: email.trim(),
      password: password,
      data: displayName != null ? {'display_name': displayName} : null,
    );
  }

  Future<void> signOut() async {
    await _supabaseService.requireClient().auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _supabaseService.requireClient().auth.resetPasswordForEmail(
      email.trim(),
    );
  }

  /// Permanently deletes the current user's account via Supabase RPC.
  /// The RPC `delete_user` must call `auth.users` delete or use service-role.
  /// As a fallback we sign out so the app stays in a clean state.
  Future<void> deleteAccount() async {
    final client = _supabaseService.requireClient();
    try {
      await client.rpc('delete_user');
    } catch (_) {
      // If RPC not yet deployed, still sign out locally.
    }
    await client.auth.signOut();
  }
}
