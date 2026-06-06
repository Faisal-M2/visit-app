import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:moyasar/moyasar.dart';
// ignore: implementation_imports
import 'package:moyasar/src/widgets/three_d_s_webview.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/config/moyasar_keys.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/features/payments/view/web_apple_pay/web_apple_pay_form.dart';
import 'package:visit_app/features/payments/viewmodel/payment_checkout_viewmodel.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

class MoyasarCheckoutView extends StatelessWidget {
  const MoyasarCheckoutView({super.key, required this.args});

  final PaymentCheckoutArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PaymentCheckoutViewModel(
        args: args,
        ticketWalletViewModel: context.read<TicketWalletViewModel>(),
        initialLocale: context.locale.languageCode,
      ),
      child: _MoyasarCheckoutBody(args: args),
    );
  }
}

class _MoyasarCheckoutBody extends StatelessWidget {
  const _MoyasarCheckoutBody({required this.args});

  final PaymentCheckoutArgs args;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PaymentCheckoutViewModel>();

    if (!MoyasarKeys.hasValidPublishableKey) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(_text(context, viewModel, 'payment.checkoutTitle')),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '${_text(context, viewModel, 'payment.keyMissing')}\n'
              '${context.t('payment.keyHelp')}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.gold, height: 1.45),
            ),
          ),
        ),
      );
    }

    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final supportsApplePaySurface = kIsWeb || isIos;
    final hasApplePayConfig =
        supportsApplePaySurface && MoyasarKeys.hasValidApplePayMerchantId;

    final paymentConfig = PaymentConfig(
      publishableApiKey: MoyasarKeys.publishableKey,
      amount: args.amountHalalas,
      description: args.description,
      metadata: args.metadata,
      merchantCountryCode: 'SA',
      creditCard: CreditCardConfig(saveCard: false, manual: false),
      applePay: hasApplePayConfig
          ? ApplePayConfig(
              merchantId: MoyasarKeys.applePayMerchantId,
              label: MoyasarKeys.applePayLabel.isNotEmpty
                  ? MoyasarKeys.applePayLabel
                  : context.t('app.name'),
              manual: false,
              saveCard: false,
            )
          : null,
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_text(context, viewModel, 'payment.checkoutTitle')),
      ),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(context).bottom > 0 ? 16 : 32,
          ),
          children: [
            Text(
              _text(context, viewModel, 'payment.secureTitle'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_text(context, viewModel, 'payment.amount')}: ${args.currencyCode} ${(args.amountHalalas / 100).toStringAsFixed(2)}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.secondaryText),
            ),
            if (viewModel.hasError && viewModel.errorMessage != null) ...[
              const SizedBox(height: 16),
              _CheckoutMessage(
                message: viewModel.errorMessage!,
                color: AppColors.fuchsia,
              ),
            ],
            const SizedBox(height: 22),
            _applePaySection(context, viewModel, paymentConfig),
            _VisitCardPaymentForm(
              paymentConfig: paymentConfig,
              viewModel: viewModel,
              onPaymentResult: (result) =>
                  _handleResult(context, viewModel, result),
            ),
          ],
        ),
      ),
    );
  }

  /// Renders the Apple Pay surface for the current platform:
  /// - web  -> Moyasar's payment form ([WebApplePayForm]), which uses a real
  ///           DOM Apple Pay button (the only flow that works on Flutter web).
  /// - iOS  -> the native Moyasar [ApplePay] widget.
  /// - otherwise -> nothing, or an "unavailable" note if the merchant id is
  ///           missing on a surface that could otherwise show Apple Pay.
  Widget _applePaySection(
    BuildContext context,
    PaymentCheckoutViewModel viewModel,
    PaymentConfig paymentConfig,
  ) {
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final supportsSurface = kIsWeb || isIos;
    if (!supportsSurface) return const SizedBox.shrink();

    final Widget child;
    if (!MoyasarKeys.hasValidApplePayMerchantId) {
      child = const _ApplePayUnavailableCard();
    } else if (kIsWeb) {
      child = WebApplePayForm(
        amountHalalas: args.amountHalalas,
        currencyCode: args.currencyCode,
        description: args.description,
        publishableApiKey: MoyasarKeys.publishableKey,
        merchantLabel: MoyasarKeys.applePayLabel.isNotEmpty
            ? MoyasarKeys.applePayLabel
            : context.t('app.name'),
        country: 'SA',
        validateMerchantUrl: 'https://api.moyasar.com/v1/applepay/initiate',
        metadata: args.metadata,
        onCompleted: (paymentId, status) =>
            _handleWebResult(context, viewModel, paymentId, status),
        onFailure: (message) =>
            _handleWebFailure(context, viewModel, message),
      );
    } else {
      child = ApplePay(
        config: paymentConfig,
        onPaymentResult: (result) => _handleResult(context, viewModel, result),
      );
    }

    return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
  }

  Future<void> _handleWebResult(
    BuildContext context,
    PaymentCheckoutViewModel viewModel,
    String paymentId,
    String status,
  ) async {
    final success = await viewModel.handleWebPaymentResult(
      paymentId: paymentId,
      status: status,
    );
    if (!context.mounted) return;

    final message = success
        ? viewModel.successMessage ??
              _text(context, viewModel, 'payment.success')
        : viewModel.errorMessage ?? _text(context, viewModel, 'payment.failed');

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  void _handleWebFailure(
    BuildContext context,
    PaymentCheckoutViewModel viewModel,
    String message,
  ) {
    viewModel.handleWebPaymentFailure(message);
    if (!context.mounted) return;
    final text = viewModel.errorMessage ?? _text(context, viewModel, 'payment.failed');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _handleResult(
    BuildContext context,
    PaymentCheckoutViewModel viewModel,
    dynamic result,
  ) async {
    final success = await viewModel.handlePaymentResult(result);
    if (!context.mounted) return;

    final message = success
        ? viewModel.successMessage ??
              _text(context, viewModel, 'payment.success')
        : viewModel.errorMessage ?? _text(context, viewModel, 'payment.failed');

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  String _text(
    BuildContext context,
    PaymentCheckoutViewModel viewModel,
    String key,
  ) {
    final value = viewModel.text(key);
    return value.isNotEmpty ? value : context.t(key);
  }
}

class _ApplePayUnavailableCard extends StatelessWidget {
  const _ApplePayUnavailableCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t('payment.applePay'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.t('payment.applePayUnavailable'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitCardPaymentForm extends StatefulWidget {
  const _VisitCardPaymentForm({
    required this.paymentConfig,
    required this.viewModel,
    required this.onPaymentResult,
  });

  final PaymentConfig paymentConfig;
  final PaymentCheckoutViewModel viewModel;
  final void Function(dynamic result) onPaymentResult;

  @override
  State<_VisitCardPaymentForm> createState() => _VisitCardPaymentFormState();
}

class _VisitCardPaymentFormState extends State<_VisitCardPaymentForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  Future<void> _submitCardPayment() async {
    if (widget.viewModel.isSubmitting) return;

    FocusManager.instance.primaryFocus?.unfocus();
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    final expiryParts = _expiryController.text.trim().split('/');
    final source = CardPaymentRequestSource(
      creditCardData: CardFormModel(
        name: _nameController.text.trim(),
        number: _digitsOnly(_cardNumberController.text),
        month: expiryParts[0],
        year: '20${expiryParts[1]}',
        cvc: _digitsOnly(_cvcController.text),
      ),
      tokenizeCard: widget.paymentConfig.creditCard?.saveCard ?? false,
      manualPayment: widget.paymentConfig.creditCard?.manual ?? false,
    );

    final paymentRequest = PaymentRequest(widget.paymentConfig, source);

    widget.viewModel.setSubmitting(true);
    final result = await Moyasar.pay(
      apiKey: widget.paymentConfig.publishableApiKey,
      paymentRequest: paymentRequest,
    );
    if (!mounted) return;
    widget.viewModel.setSubmitting(false);

    if (result is PaymentResponse &&
        result.status == PaymentStatus.initiated &&
        result.source is CardPaymentResponseSource) {
      final paymentSource = result.source as CardPaymentResponseSource;
      final transactionUrl = paymentSource.transactionUrl;
      if (transactionUrl == null || transactionUrl.isEmpty) {
        result.status = PaymentStatus.failed;
        paymentSource.message = context.t('payment.threeDsMissing');
        widget.onPaymentResult(result);
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          maintainState: false,
          builder: (context) => ThreeDSWebView(
            transactionUrl: transactionUrl,
            on3dsDone: (String status, String message) {
              if (status == PaymentStatus.paid.name) {
                result.status = PaymentStatus.paid;
              } else if (status == PaymentStatus.authorized.name) {
                result.status = PaymentStatus.authorized;
              } else {
                result.status = PaymentStatus.failed;
                paymentSource.message = message;
              }

              Navigator.of(context).pop();
              widget.onPaymentResult(result);
            },
          ),
        ),
      );
      return;
    }

    widget.onPaymentResult(result);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;

    return Form(
      key: _formKey,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _text('payment.cardDetails'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            _PaymentTextField(
              controller: _nameController,
              hintText: _text('payment.nameOnCard'),
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: _validateName,
            ),
            const SizedBox(height: 12),
            _PaymentTextField(
              controller: _cardNumberController,
              hintText: _text('payment.cardNumber'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: _validateCardNumber,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(19),
                _CardNumberFormatter(),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PaymentTextField(
                    controller: _expiryController,
                    hintText: _text('payment.expiry'),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: _validateExpiry,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                      _CardExpiryFormatter(),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PaymentTextField(
                    controller: _cvcController,
                    hintText: _text('payment.cvc'),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    validator: _validateCvc,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: viewModel.isSubmitting ? null : _submitCardPayment,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: viewModel.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      '${_text('payment.pay')} ${(widget.paymentConfig.amount / 100).toStringAsFixed(2)} ${widget.paymentConfig.currency}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  String _text(String key) {
    final value = widget.viewModel.text(key);
    return value.isNotEmpty ? value : context.t(key);
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return _text('payment.nameRequired');
    if (name.length < 2) return _text('payment.nameInvalid');
    return null;
  }

  String? _validateCardNumber(String? value) {
    final number = _digitsOnly(value ?? '');
    if (number.isEmpty) return _text('payment.cardRequired');
    if (number.length < 12 || number.length > 19) {
      return _text('payment.cardInvalid');
    }
    return null;
  }

  String? _validateExpiry(String? value) {
    final expiry = (value ?? '').trim();
    final match = RegExp(r'^(\d{2})\/(\d{2})$').firstMatch(expiry);
    if (match == null) return _text('payment.expiryInvalid');

    final month = int.tryParse(match.group(1)!);
    final shortYear = int.tryParse(match.group(2)!);
    if (month == null || shortYear == null || month < 1 || month > 12) {
      return _text('payment.expiryDateInvalid');
    }

    final fullYear = 2000 + shortYear;
    final now = DateTime.now();
    final cardValidUntil = DateTime(fullYear, month + 1);
    final currentMonth = DateTime(now.year, now.month);
    if (cardValidUntil.isBefore(currentMonth)) {
      return _text('payment.cardExpired');
    }
    return null;
  }

  String? _validateCvc(String? value) {
    final cvc = _digitsOnly(value ?? '');
    if (cvc.isEmpty) return _text('payment.cvcRequired');
    if (cvc.length < 3 || cvc.length > 4) {
      return _text('payment.cvcInvalid');
    }
    return null;
  }
}

class _PaymentTextField extends StatelessWidget {
  const _PaymentTextField({
    required this.controller,
    required this.hintText,
    required this.keyboardType,
    required this.textInputAction,
    required this.validator,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final FormFieldValidator<String> validator;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: AppColors.primaryText),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColors.mutedText),
        filled: true,
        fillColor: AppColors.elevatedSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.blue),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.fuchsia),
        ),
      ),
    );
  }
}

class _CheckoutMessage extends StatelessWidget {
  const _CheckoutMessage({required this.message, required this.color});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: TextStyle(color: color, height: 1.35)),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _CardExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final month = digits.length >= 2 ? digits.substring(0, 2) : digits;
    final year = digits.length > 2 ? digits.substring(2) : '';
    final formatted = year.isEmpty ? month : '$month/$year';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
