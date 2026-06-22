import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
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

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
    String? accountType,
    String? companyName,
    String? permitNumber,
  }) async {
    final data = <String, dynamic>{
      if (displayName != null) 'display_name': displayName,
      if (accountType != null) 'account_type': accountType,
      if (companyName != null) 'company_name': companyName,
      if (permitNumber != null) 'permit_number': permitNumber,
    };
    final response = await _supabaseService.requireClient().auth.signUp(
      email: email.trim(),
      password: password,
      data: data.isEmpty ? null : data,
    );

    // Supabase does NOT raise an error when signing up with an email that
    // already has a confirmed account — that's intentional (email-enumeration
    // protection). The tell is an empty `identities` list on the returned user.
    final identities = response.user?.identities;
    if (response.user != null && (identities == null || identities.isEmpty)) {
      throw const AuthException(
        'An account with this email already exists.',
        code: 'user_already_exists',
      );
    }

    return response;
  }

  /// Sign in with Google.
  ///
  /// Web uses Supabase's OAuth redirect flow (the native `google_sign_in`
  /// `signIn()` is unsupported on web). Mobile uses the native Google Sign-In
  /// SDK + Supabase id-token flow.
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      // Redirects the page to Google, then back to this origin once Supabase
      // has processed the callback. supabase_flutter restores the session
      // from the returned URL automatically.
      await _supabaseService.requireClient().auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: Uri.base.origin,
      );
      return;
    }

    final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'] ?? '';

    final googleSignIn = GoogleSignIn(
      serverClientId: webClientId.isNotEmpty ? webClientId : null,
    );

    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception('Google sign-in cancelled');
    }

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    final accessToken = googleAuth.accessToken;

    if (idToken == null) {
      throw Exception('No ID token from Google');
    }

    await _supabaseService.requireClient().auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }

  /// Sign in with Apple.
  ///
  /// Web uses Supabase's OAuth redirect flow; mobile/desktop use the native
  /// Sign In with Apple credential + Supabase id-token flow.
  Future<void> signInWithApple() async {
    if (kIsWeb) {
      await _supabaseService.requireClient().auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: Uri.base.origin,
      );
      return;
    }

    // Generate a random nonce for security.
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final idToken = credential.identityToken;
    if (idToken == null) {
      throw Exception('No ID token from Apple');
    }

    await _supabaseService.requireClient().auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );
  }

  /// Generates a cryptographically-secure random nonce.
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  /// Confirms a freshly signed-up email with the 6-digit code Supabase emailed.
  /// On success Supabase issues a session (the user becomes signed in).
  Future<void> verifySignUpOtp({
    required String email,
    required String token,
  }) async {
    await _supabaseService.requireClient().auth.verifyOTP(
      type: OtpType.signup,
      email: email.trim(),
      token: token.trim(),
    );
  }

  /// Re-sends the sign-up confirmation code to [email].
  Future<void> resendSignUpOtp(String email) async {
    await _supabaseService.requireClient().auth.resend(
      type: OtpType.signup,
      email: email.trim(),
    );
  }

  Future<void> signOut() async {
    await _supabaseService.requireClient().auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _supabaseService.requireClient().auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: kIsWeb
          ? 'https://visitapp.sa/reset-password'
          : 'visitapp://reset-password',
    );
  }

  Future<void> updatePassword(String newPassword) async {
    await _supabaseService.requireClient().auth.updateUser(
      UserAttributes(password: newPassword),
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
