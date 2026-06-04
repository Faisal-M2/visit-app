import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

extension L10nX on BuildContext {
  String t(String key, {List<String>? args, Map<String, String>? namedArgs}) {
    return tr(key, args: args, namedArgs: namedArgs);
  }

  String copyOr(String key, Map<String, String> copy) {
    final value = copy[key]?.trim();
    return value == null || value.isEmpty ? t(key) : value;
  }

  String get localeCode => locale.languageCode;
}
