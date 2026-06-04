import 'package:flutter/widgets.dart';

class AppLocale {
  AppLocale._();

  static const Locale english = Locale('en');
  static const Locale arabic = Locale('ar');
  static const Locale fallback = english;
  static const String translationsPath = 'assets/translations';

  static const List<Locale> supported = [english, arabic];

  static String normalize(String locale) =>
      locale.toLowerCase().startsWith('ar')
      ? arabic.languageCode
      : english.languageCode;

  static bool isRtl(Locale locale) =>
      locale.languageCode == arabic.languageCode;
}
