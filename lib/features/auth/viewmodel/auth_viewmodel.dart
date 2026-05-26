import 'dart:async';

import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/services/auth_service.dart';

enum AuthMode { signIn, signUp }

class AuthViewModel extends BaseViewModel {
  AuthViewModel({AuthService? authService})
    : _authService = authService ?? AuthService.instance {
    _subscribeToAuthChanges();
  }

  final AuthService _authService;
  StreamSubscription<dynamic>? _authSub;

  AuthMode _mode = AuthMode.signIn;
  String? _successMessage;
  bool _obscurePassword = true;

  AuthMode get mode => _mode;
  String? get successMessage => _successMessage;
  bool get obscurePassword => _obscurePassword;
  bool get isAuthenticated => _authService.isAuthenticated;
  bool get isTicketScanner {
    final meta = _authService.currentUser?.appMetadata ?? {};
    final role = meta['role']?.toString().toLowerCase();
    final roles = meta['roles'];

    return role == 'ticket_scanner' ||
        role == 'scanner' ||
        role == 'ticket-scanner' ||
        roles is List &&
            roles
                .map((value) => value.toString().toLowerCase())
                .any(
                  (value) =>
                      value == 'ticket_scanner' ||
                      value == 'scanner' ||
                      value == 'ticket-scanner',
                );
  }

  String? get currentUserEmail => _authService.currentUser?.email;

  String get currentUserDisplayName {
    final meta = _authService.currentUser?.userMetadata;
    final name = meta?['display_name'] as String?;
    return name?.isNotEmpty == true
        ? name!
        : currentUserEmail?.split('@').first ?? 'Traveller';
  }

  /// Subscribe to Supabase auth state changes so every widget watching
  /// this ViewModel rebuilds automatically on sign-in / sign-out.
  void _subscribeToAuthChanges() {
    try {
      _authSub = _authService.authStateChanges.listen((_) {
        notifyListeners();
      });
    } catch (_) {
      // Supabase not yet initialised (e.g. in tests) — skip.
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void switchMode(AuthMode mode) {
    _mode = mode;
    _successMessage = null;
    setIdle();
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.signInWithEmail(email: email, password: password);
      setSuccess();
      return true;
    } catch (e) {
      setError(_friendlyError(e));
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      _successMessage =
          'Account created! Please check your email to verify your account.';
      setSuccess();
      return true;
    } catch (e) {
      setError(_friendlyError(e));
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      setIdle();
    } catch (e) {
      setError(_friendlyError(e));
    }
  }

  Future<bool> resetPassword(String email) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.sendPasswordResetEmail(email);
      _successMessage = 'Password reset email sent. Please check your inbox.';
      setSuccess();
      return true;
    } catch (e) {
      setError(_friendlyError(e));
      return false;
    }
  }

  Future<bool> deleteAccount() async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.deleteAccount();
      setIdle();
      return true;
    } catch (e) {
      setError(_friendlyError(e));
      return false;
    }
  }

  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid_credentials')) {
      return 'Invalid email or password. Please try again.';
    }
    if (msg.contains('email already registered') ||
        msg.contains('user_already_exists')) {
      return 'An account with this email already exists.';
    }
    if (msg.contains('password should be at least')) {
      return 'Password must be at least 6 characters.';
    }
    if (msg.contains('network') || msg.contains('socketexception')) {
      return 'Network error. Please check your connection.';
    }
    return 'Something went wrong. Please try again.';
  }
}
