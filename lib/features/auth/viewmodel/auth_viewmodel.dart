import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/services/auth_service.dart';

enum AuthMode { signIn, signUp }
enum AuthNavEvent { passwordRecovery }

class AuthViewModel extends BaseViewModel {
  AuthViewModel({AuthService? authService})
    : _authService = authService ?? AuthService.instance {
    _subscribeToAuthChanges();
  }

  final AuthService _authService;
  StreamSubscription<dynamic>? _authSub;

  /// Holds the most recent unconsumed nav event. Exists because the
  /// password-recovery event can fire while SplashView is still on
  /// screen — i.e. before MainTabsView exists to subscribe to
  /// [navigationStream]. A plain broadcast stream has no listeners at
  /// that moment, so the event would otherwise be emitted and lost.
  /// MainTabsView calls [consumePendingNavEvent] once, right after it
  /// subscribes, to recover from that race.
  AuthNavEvent? _pendingNavEvent;

  final _navigationController = StreamController<AuthNavEvent>.broadcast();

  /// Live stream of nav intents for listeners that are already
  /// subscribed when the event fires (the normal case: app already
  /// running, link tapped from background/terminated state after
  /// MainTabsView has mounted).
  Stream<AuthNavEvent> get navigationStream => _navigationController.stream;

  /// One-shot read of a nav event that fired before anyone was
  /// listening. Returns null if there's nothing pending. Clears the
  /// value on read so it's only ever acted on once.
  AuthNavEvent? consumePendingNavEvent() {
    final event = _pendingNavEvent;
    _pendingNavEvent = null;
    return event;
  }

  AuthMode _mode = AuthMode.signIn;
  String? _successMessage;
  bool _obscurePassword = true;
  bool _obscureConfirmedPassword = true;

  AuthMode get mode => _mode;
  String? get successMessage => _successMessage;
  bool get obscurePassword => _obscurePassword;
  bool get obscureConfirmedPassword => _obscureConfirmedPassword;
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
        : currentUserEmail?.split('@').first ?? tr('auth.fallbackName');
  }

  /// Subscribe to Supabase auth state changes so every widget watching
  /// this ViewModel rebuilds automatically on sign-in / sign-out.
  /// Added a stream that emits when password recovery is detected
  void _subscribeToAuthChanges() {
    try {
      _authSub = _authService.authStateChanges.listen((data) {
        if (data.event == AuthChangeEvent.passwordRecovery) {
          // Store it for late subscribers AND emit it live, so
          // whichever path is listening (or listens shortly after)
          // picks it up. See _pendingNavEvent doc comment above.
          _pendingNavEvent = AuthNavEvent.passwordRecovery;
          _navigationController.add(AuthNavEvent.passwordRecovery);
        }
        notifyListeners();
      });
    } catch (_) {
      // Supabase not yet initialised (e.g. in tests) — skip.
    }
  }

  // ── ADD this method, near the other public methods (e.g. after
  //    consumePendingNavEvent, or near resetPassword/updatePassword) ──

  /// Test-only: simulates a password-recovery auth event without
  /// needing a real Supabase email (useful given the free-tier email
  /// rate limit). Exercises the same pending-event + stream path the
  /// real AuthChangeEvent.passwordRecovery listener uses, so it tests
  /// the navigation chain faithfully. Does NOT fake a session — if
  /// updatePassword() is called afterward, it acts on whatever session
  /// (if any) is already active. Guard call sites with kDebugMode;
  /// never call this from production code paths.
  @visibleForTesting
  void debugTriggerPasswordRecovery() {
    _pendingNavEvent = AuthNavEvent.passwordRecovery;
    _navigationController.add(AuthNavEvent.passwordRecovery);
    notifyListeners();
  }

  void setForgotPasswordError(String message) {
    setError(message);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _navigationController.close();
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
  void toggleConfirmedPasswordVisibility() {
    _obscureConfirmedPassword = !_obscureConfirmedPassword;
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
    String? accountType,
    String? companyName,
    String? permitNumber,
  }) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
        accountType: accountType,
        companyName: companyName,
        permitNumber: permitNumber,
      );
      _successMessage = tr('auth.accountCreated');
      setSuccess();
      return true;
    } catch (e) {
      setError(_friendlyError(e));
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.signInWithGoogle();
      setSuccess();
      return true;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancelled') || msg.contains('canceled')) {
        setIdle();
        return false;
      }
      setError(_friendlyError(e));
      return false;
    }
  }

  Future<bool> signInWithApple() async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.signInWithApple();
      setSuccess();
      return true;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancelled') ||
          msg.contains('canceled') ||
          msg.contains('authorizationerror 1001')) {
        setIdle();
        return false;
      }
      setError(_friendlyError(e));
      return false;
    }
  }

  /// Confirms the sign-up email with the 6-digit [token]. On success Supabase
  /// issues a session, so the auth-state listener routes the user in.
  Future<bool> verifyOtp({required String email, required String token}) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.verifySignUpOtp(email: email, token: token);
      setSuccess();
      return true;
    } catch (e) {
      setError(_friendlyError(e));
      return false;
    }
  }

  /// Re-sends the sign-up confirmation code to [email].
  Future<bool> resendOtp(String email) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.resendSignUpOtp(email);
      _successMessage = tr('auth.codeResent');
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

  /// Signs out if there's an active session, clears any pending
  /// recovery nav state, and swallows errors — safe to call from both
  /// the post-success path and the back-button/abandon path, even if
  /// already signed out (e.g. updatePassword's own sign-out already ran).
  Future<void> signOutFromRecovery() async {
    _pendingNavEvent = null;
    if (isAuthenticated) {
      try {
        await _authService.signOut();
      } catch (_) {
        // Already signed out or sign-out failed — nothing more useful
        // to do here; navigation should proceed regardless.
      }
    }
  }

  Future<bool> resetPassword(String email) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.sendPasswordResetEmail(email);
      _successMessage = tr('auth.passwordResetSent');
      setSuccess();
      return true;
    } catch (e) {
      setError(_friendlyError(e));
      return false;
    }
  }

  Future<bool> updatePassword(String newPassword) async {
    if (isLoading) return false;
    setLoading();
    try {
      await _authService.updatePassword(newPassword);
      // Sign out immediately after a successful recovery-flow password
      // update. This clears the "in recovery" session Supabase
      // established from the reset link, so there's nothing left for
      // the SDK to re-emit passwordRecovery against, and the user signs
      // back in fresh with their new password — confirming it actually
      // works, rather than silently continuing on the old session.
      await signOutFromRecovery();
      _pendingNavEvent = null;
      _successMessage = tr('auth.passwordUpdateSuccess');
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
    // Surface the real error to the terminal/console; users only see the
    // friendly message returned below.
    debugPrint('Auth error: $e');
    final msg = e.toString().toLowerCase();
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid_credentials')) {
      return tr('auth.invalidCredentials');
    }
    if (msg.contains('email already registered') ||
        msg.contains('user_already_exists')) {
      return tr('auth.emailExists');
    }
    if (msg.contains('same_password') ||
        msg.contains('should be different from the old password')) {
      return tr('auth.passwordSameAsOld');
    }
    if (msg.contains('password should be at least')) {
      return tr('auth.passwordMin');
    }
    if (msg.contains('token has expired') ||
        msg.contains('otp_expired') ||
        ((msg.contains('token') || msg.contains('otp')) &&
            msg.contains('invalid'))) {
      return tr('auth.codeInvalid');
    }
    if (msg.contains('network') || msg.contains('socketexception')) {
      return tr('errors.network');
    }
    return tr('errors.genericTryAgain');
  }
}
