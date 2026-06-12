import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:moyasar/moyasar.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/config/moyasar_keys.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/features/payments/view/web_apple_pay/web_apple_pay_form.dart';
import 'package:visit_app/features/payments/viewmodel/payment_checkout_viewmodel.dart';
import 'package:visit_app/features/payments/widgets/card_payment_form.dart';
import 'package:visit_app/features/payments/widgets/checkout_messages.dart';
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
              CheckoutMessage(
                message: viewModel.errorMessage!,
                color: AppColors.fuchsia,
              ),
            ],
            const SizedBox(height: 22),
            _applePaySection(context, viewModel, paymentConfig),
            VisitCardPaymentForm(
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
      child = const ApplePayUnavailableCard();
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
        onFailure: (message) => _handleWebFailure(context, viewModel, message),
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
    final text =
        viewModel.errorMessage ?? _text(context, viewModel, 'payment.failed');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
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
