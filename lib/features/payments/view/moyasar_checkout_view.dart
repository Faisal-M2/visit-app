import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:moyasar/moyasar.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/config/moyasar_keys.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/payments/view/payment_success_view.dart';
import 'package:visit_app/features/payments/view/web_apple_pay/web_apple_pay_form.dart';
import 'package:visit_app/features/payments/view/web_card/web_card_form.dart';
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
            // Card entry: web uses Moyasar's moyasar.js form (handles 3DS in the
            // browser via redirect); native keeps the Flutter card form + webview.
            if (kIsWeb)
              WebCardForm(
                amountHalalas: args.amountHalalas,
                currencyCode: args.currencyCode,
                description: args.description,
                publishableApiKey: MoyasarKeys.publishableKey,
                metadata: args.metadata,
                onCompleted: (paymentId, status) =>
                    _handleWebResult(context, viewModel, paymentId, status),
                onFailure: (message) =>
                    _handleWebFailure(context, viewModel, message),
              )
            else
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
    // Card payments are not yet final here: moyasar.js calls on_completed, then
    // redirects the page to 3-D Secure and back to callback_url. The booking
    // context was saved when checkout opened, so the paid ticket is recovered on
    // return (see MainTabsView). Let the redirect proceed.
    final completedInPage = status == 'paid' || status == 'authorized';
    if (!completedInPage) return;

    // In-page completion (Apple Pay / non-3DS) — verify + issue now.
    final success = await viewModel.handleWebPaymentResult(
      paymentId: paymentId,
      status: status,
    );
    if (!context.mounted) return;

    if (!success && viewModel.requiresReauth) {
      await _promptReauth(context, viewModel);
      return;
    }

    if (!success && viewModel.ticketPending) {
      _routeToPendingTicket(context, viewModel);
      return;
    }

    if (success) {
      await viewModel.clearInFlightWebContext();
      if (!context.mounted) return;
      _showSuccess(context);
      return;
    }

    final message =
        viewModel.errorMessage ?? _text(context, viewModel, 'payment.failed');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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

    if (!success && viewModel.requiresReauth) {
      await _promptReauth(context, viewModel);
      return;
    }

    if (!success && viewModel.ticketPending) {
      _routeToPendingTicket(context, viewModel);
      return;
    }

    if (success) {
      _showSuccess(context);
      return;
    }

    final message =
        viewModel.errorMessage ?? _text(context, viewModel, 'payment.failed');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Replaces the checkout screen with a clean success confirmation. The ticket
  /// is already issued and the wallet refreshed by the ViewModel, so the screen's
  /// "View my ticket" CTA is instant. Replacing (not pushing) also lets the
  /// destination screen's awaited result resolve without a second navigation.
  void _showSuccess(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PaymentSuccessView(title: args.destination.title),
      ),
    );
  }

  /// Shown when a payment succeeded at Moyasar but the session died before the
  /// ticket could be granted: tell the user clearly and route them to sign in
  /// again. The paid ticket was saved as a pending grant, so it is redeemed by
  /// the wallet once they are signed back in — no charge is lost.
  Future<void> _promptReauth(
    BuildContext context,
    PaymentCheckoutViewModel viewModel,
  ) async {
    final message = _text(context, viewModel, 'errors.sessionExpired');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    final signedIn = await AuthScreen.push(
      context,
      headline: message,
      isRequired: true,
    );
    // Pop back as "booked": the destination flow then opens My Tickets, where
    // the pending grant is redeemed and the recovered ticket appears.
    if (signedIn == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  /// Payment succeeded but the ticket could not be issued synchronously. Tell
  /// the user it is on the way and route to My Tickets, where the saved pending
  /// grant is redeemed on load.
  void _routeToPendingTicket(
    BuildContext context,
    PaymentCheckoutViewModel viewModel,
  ) {
    final message = _text(context, viewModel, 'payment.ticketPending');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).pop(true);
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
