import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:visit_app/app.dart';
import 'package:visit_app/core/localization/app_locale.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/features/main_tabs/view/main_tabs_view.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await dotenv.load(fileName: '.env');
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    SupabaseService.isSupabaseInitialized = true;
  });

  testWidgets('Visit Sharqia app shell renders', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocale.supported,
        path: AppLocale.translationsPath,
        fallbackLocale: AppLocale.fallback,
        child: const VisitSharqiaApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(MainTabsView), findsOneWidget);
  });
}
