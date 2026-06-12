import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─────────────────────────────────────────────────────────────
// SessionExpiredException — a dead session that needs re-auth
// ─────────────────────────────────────────────────────────────

/// Thrown when a Supabase session has expired and could not be refreshed
/// (e.g. the refresh token itself is dead after a long absence). Callers should
/// treat this as "sign in again required" and route the user to re-auth.
class SessionExpiredException implements Exception {
  const SessionExpiredException([this.message]);

  final String? message;

  @override
  String toString() =>
      'SessionExpiredException: ${message ?? 'session expired, re-authentication required'}';
}

// ─────────────────────────────────────────────────────────────
// SupabaseService — Supabase client access + session freshness
// ─────────────────────────────────────────────────────────────

class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  static bool isSupabaseInitialized = false;

  SupabaseClient? get client {
    if (!isSupabaseInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (e) {
      debugPrint('Error accessing Supabase client: $e');
      return null;
    }
  }

  SupabaseClient requireClient() {
    final supabaseClient = client;
    if (supabaseClient == null) {
      throw StateError('Supabase is not initialized');
    }
    return supabaseClient;
  }

  User? get currentUser => client?.auth.currentUser;

  bool get isAuthenticated => currentUser != null;

  /// Returns a valid access token for the signed-in user, refreshing the
  /// session first if it has expired or is about to (within [buffer]).
  ///
  /// This is the guard every privileged backend call should route through so a
  /// token that went stale while the app/tab was backgrounded is renewed
  /// *before* the request — instead of relying on the SDK's auto-refresh timer,
  /// which is throttled or suspended in a backgrounded browser tab (the app's
  /// primary, web/Vercel, target).
  ///
  /// - Returns `null` when there is no session (caller treats as "signed out").
  /// - Throws [SessionExpiredException] when a refresh was required but failed
  ///   (dead refresh token) so the caller can prompt for re-authentication.
  Future<String?> ensureFreshSession({
    Duration buffer = const Duration(seconds: 60),
  }) async {
    final session = client?.auth.currentSession;
    if (session == null) return null;

    if (!_needsRefresh(session, buffer)) return session.accessToken;

    try {
      final response = await requireClient().auth.refreshSession();
      final refreshed = response.session ?? client?.auth.currentSession;
      final token = refreshed?.accessToken;
      if (token == null || token.isEmpty) {
        throw const SessionExpiredException('refresh returned no session');
      }
      return token;
    } on SessionExpiredException {
      rethrow;
    } catch (e) {
      debugPrint('Unable to refresh Supabase session: $e');
      throw SessionExpiredException(e.toString());
    }
  }

  bool _needsRefresh(Session session, Duration buffer) {
    if (session.isExpired) return true;
    final expiresAt = session.expiresAt;
    if (expiresAt == null) return false;
    final secondsLeft =
        expiresAt - DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return secondsLeft <= buffer.inSeconds;
  }

  /// Best-effort session refresh that never throws — used at bootstrap and on
  /// app resume, where a failure must not crash the flow. Privileged calls use
  /// [ensureFreshSession] instead so they can react to a hard expiry.
  Future<void> refreshExpiredSession() async {
    try {
      await ensureFreshSession();
    } catch (e) {
      debugPrint('Unable to refresh expired Supabase session: $e');
    }
  }
}
