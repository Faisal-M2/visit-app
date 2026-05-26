import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  Future<void> refreshExpiredSession() async {
    final session = client?.auth.currentSession;
    if (session == null || !session.isExpired) return;

    try {
      await requireClient().auth.refreshSession();
    } catch (e) {
      debugPrint('Unable to refresh expired Supabase session: $e');
    }
  }
}
