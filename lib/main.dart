import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:visit_app/app.dart';
import 'package:visit_app/core/localization/app_locale.dart';
import 'package:visit_app/data/services/cache_service.dart';
import 'package:visit_app/data/services/favorites_service.dart';
import 'package:visit_app/data/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl == null ||
      supabaseAnonKey == null ||
      supabaseUrl.isEmpty ||
      supabaseAnonKey.isEmpty) {
    throw StateError('Missing Supabase configuration in .env');
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      autoRefreshToken: true,
      // On web, use the implicit flow so OAuth redirects return the tokens
      // directly in the URL fragment. The PKCE flow relies on a code verifierx`
      // that can fail to persist across the full-page redirect on web, leaving
      // the user stuck on `?code=` and signed out. Mobile keeps PKCE.
      authFlowType: kIsWeb ? AuthFlowType.implicit : AuthFlowType.pkce,
    ),
  );
  SupabaseService.isSupabaseInitialized = true;
  await SupabaseService.instance.refreshExpiredSession();
  await CacheService.instance.init();
  await FavoritesService.instance.init();

  runApp(
    EasyLocalization(
      supportedLocales: AppLocale.supported,
      path: AppLocale.translationsPath,
      fallbackLocale: AppLocale.fallback,
      child: VisitSharqiaApp(),
    ),
  );
}
    