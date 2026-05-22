class MoyasarKeys {
  MoyasarKeys._();

  static const String hardcodedPublishableKey = '';

  static const String publishableKey = String.fromEnvironment(
    'MOYASAR_PUBLISHABLE_KEY',
    defaultValue: hardcodedPublishableKey,
  );

  static const String hardcodedApplePayMerchantId = '';

  static const String applePayMerchantId = String.fromEnvironment(
    'MOYASAR_APPLE_PAY_MERCHANT_ID',
    defaultValue: hardcodedApplePayMerchantId,
  );

  static const String applePayLabel = String.fromEnvironment(
    'MOYASAR_APPLE_PAY_LABEL',
    defaultValue: 'Visit Al Ula',
  );

  static bool get hasValidPublishableKey =>
      publishableKey.startsWith('pk_') && publishableKey.trim().isNotEmpty;

  static bool get hasValidApplePayMerchantId =>
      applePayMerchantId.startsWith('merchant.') &&
      applePayMerchantId.trim().isNotEmpty;
}
