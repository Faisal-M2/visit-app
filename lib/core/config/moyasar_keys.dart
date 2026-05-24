import 'package:flutter_dotenv/flutter_dotenv.dart';

class MoyasarKeys {
  MoyasarKeys._();

  static const String hardcodedPublishableKey = '';

  static const String _publishableKeyFromEnvironment = String.fromEnvironment(
    'MOYASAR_PUBLISHABLE_KEY',
    defaultValue: hardcodedPublishableKey,
  );

  static const String hardcodedApplePayMerchantId = '';

  static const String _applePayMerchantIdFromEnvironment =
      String.fromEnvironment(
        'MOYASAR_APPLE_PAY_MERCHANT_ID',
        defaultValue: hardcodedApplePayMerchantId,
      );

  static const String _applePayLabelFromEnvironment = String.fromEnvironment(
    'MOYASAR_APPLE_PAY_LABEL',
    defaultValue: 'Visit Sharqia',
  );

  static String get publishableKey => _cleanPublishableKey(
    _publishableKeyFromEnvironment.isNotEmpty
        ? _publishableKeyFromEnvironment
        : dotenv.env['MOYASAR_PUBLISHABLE_KEY'] ?? hardcodedPublishableKey,
  );

  static String get applePayMerchantId =>
      _applePayMerchantIdFromEnvironment.isNotEmpty
      ? _applePayMerchantIdFromEnvironment
      : dotenv.env['MOYASAR_APPLE_PAY_MERCHANT_ID'] ??
            hardcodedApplePayMerchantId;

  static String get applePayLabel => _applePayLabelFromEnvironment.isNotEmpty
      ? _applePayLabelFromEnvironment
      : dotenv.env['MOYASAR_APPLE_PAY_LABEL'] ?? 'Visit Sharqia';

  static bool get hasValidPublishableKey =>
      publishableKey.startsWith('pk_') && publishableKey.trim().isNotEmpty;

  static bool get hasValidApplePayMerchantId =>
      applePayMerchantId.startsWith('merchant.') &&
      applePayMerchantId.trim().isNotEmpty;

  static String _cleanPublishableKey(String value) {
    final trimmed = value.trim();
    final keyStart = trimmed.indexOf('pk_');
    if (keyStart <= 0) return trimmed;
    return trimmed.substring(keyStart);
  }
}
