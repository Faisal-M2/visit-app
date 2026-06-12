import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moyasar/moyasar.dart';
// ignore: implementation_imports
import 'package:moyasar/src/widgets/three_d_s_webview.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/payments/viewmodel/payment_checkout_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// VisitCardPaymentForm — credit/debit card entry form that submits
// payments to Moyasar (incl. the 3-D Secure web view step)
// ─────────────────────────────────────────────────────────────

/// Card payment form used by the Moyasar checkout view
/// (`MoyasarCheckoutView`). Collects cardholder name, card number,
/// expiry and CVC, submits the payment via [Moyasar.pay], drives the
/// 3-D Secure web view when required, and reports the outcome through
/// [onPaymentResult].
class VisitCardPaymentForm extends StatefulWidget {
  const VisitCardPaymentForm({
    super.key,
    required this.paymentConfig,
    required this.viewModel,
    required this.onPaymentResult,
  });

  final PaymentConfig paymentConfig;
  final PaymentCheckoutViewModel viewModel;
  final void Function(dynamic result) onPaymentResult;

  @override
  State<VisitCardPaymentForm> createState() => _VisitCardPaymentFormState();
}

class _VisitCardPaymentFormState extends State<VisitCardPaymentForm> {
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

// ─────────────────────────────────────────────────────────────
// _PaymentTextField — styled TextFormField shared by the card form
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// _CardNumberFormatter — groups card number digits in blocks of 4
// ─────────────────────────────────────────────────────────────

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

// ─────────────────────────────────────────────────────────────
// _CardExpiryFormatter — formats expiry digits as MM/YY
// ─────────────────────────────────────────────────────────────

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
