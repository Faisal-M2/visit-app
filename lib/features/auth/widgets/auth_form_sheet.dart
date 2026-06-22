import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/widgets/visit_text_field.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/auth/widgets/auth_banner.dart';
import 'package:visit_app/features/auth/widgets/otp_verification_sheet.dart';
import 'package:visit_app/features/auth/widgets/social_auth_widgets.dart';
import 'package:visit_app/features/auth/utils/password_rules.dart';

// ─────────────────────────────────────────────────────────────
// AuthFormSheet — sign-in / sign-up bottom sheet form
// ─────────────────────────────────────────────────────────────

/// Modal bottom sheet with the sign-in / sign-up form (tabs, fields,
/// social buttons). Shown from [AuthScreen]; pops `true` on success.
class AuthFormSheet extends StatefulWidget {
  const AuthFormSheet({super.key});

  @override
  State<AuthFormSheet> createState() => _AuthFormSheetState();
}

class _AuthFormSheetState extends State<AuthFormSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _companyNameCtrl = TextEditingController();
  final _permitNumberCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  /// Selected account type for sign-up. Defaults to a normal user.
  String _accountType = 'user';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().switchMode(AuthMode.signIn);
    });
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<AuthViewModel>().switchMode(
          _tabController.index == 0 ? AuthMode.signIn : AuthMode.signUp,
        );
        _formKey.currentState?.reset();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _companyNameCtrl.dispose();
    _permitNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24 + bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            // Tabs
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.secondaryText,
                indicator: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
                tabs: [
                  Tab(text: context.t('common.signIn')),
                  Tab(text: context.t('common.createAccount')),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Column(
                key: ValueKey(viewModel.mode),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (viewModel.mode == AuthMode.signUp) ...[
                    VisitTextField(
                      controller: _nameCtrl,
                      label: context.t('auth.fullName'),
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 14),
                    _AccountTypeSelector(
                      value: _accountType,
                      onChanged: (v) => setState(() => _accountType = v),
                    ),
                    const SizedBox(height: 14),
                    if (_accountType == 'company') ...[
                      VisitTextField(
                        controller: _companyNameCtrl,
                        label: context.t('auth.companyName'),
                        icon: Icons.apartment_rounded,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? context.t('auth.companyNameRequired')
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_accountType == 'tour_guide') ...[
                      VisitTextField(
                        controller: _permitNumberCtrl,
                        label: context.t('auth.permitNumber'),
                        icon: Icons.badge_outlined,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? context.t('auth.permitNumberRequired')
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                  VisitTextField(
                    controller: _emailCtrl,
                    label: context.t('auth.email'),
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return context.t('auth.emailRequired');
                      }
                      if (!v.contains('@')) {
                        return context.t('auth.emailInvalid');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  VisitTextField(
                    controller: _passwordCtrl,
                    label: context.t('auth.password'),
                    icon: Icons.lock_outline,
                    obscureText: viewModel.obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        viewModel.obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      onPressed: viewModel.togglePasswordVisibility,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return context.t('auth.passwordRequired');
                      }
                      if (viewModel.mode == AuthMode.signUp) {
                        final failureKey = PasswordRules.firstFailure(
                          v,
                          email: _emailCtrl.text.trim(),
                        );
                        if (failureKey != null) return context.t(failureKey);
                      }
                      return null;
                    },
                  ),
                  if (viewModel.mode == AuthMode.signIn)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: _handleForgotPassword,
                        child: Text(
                          context.t('auth.forgotPassword'),
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 14),
                ],
              ),
            ),
            if (viewModel.hasError && viewModel.errorMessage != null)
              AuthBanner(text: viewModel.errorMessage!, isError: true),
            if (viewModel.successMessage != null)
              AuthBanner(text: viewModel.successMessage!, isError: false),
            const SizedBox(height: 4),
            FilledButton(
              onPressed: viewModel.isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.fuchsia,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: viewModel.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      viewModel.mode == AuthMode.signIn
                          ? context.t('common.signIn')
                          : context.t('common.createAccount'),
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            // Social sign-in divider & buttons
            const SocialDivider(),
            const SizedBox(height: 14),
            SocialButtons(
              onSuccess: () {
                if (mounted) Navigator.of(context).pop(true);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final viewModel = context.read<AuthViewModel>();
    if (viewModel.mode == AuthMode.signIn) {
      final success = await viewModel.signIn(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (success && mounted) Navigator.of(context).pop(true);
    } else {
      final success = await viewModel.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        displayName: _nameCtrl.text.trim().isNotEmpty
            ? _nameCtrl.text.trim()
            : null,
        accountType: _accountType,
        companyName:
            _accountType == 'company' && _companyNameCtrl.text.trim().isNotEmpty
            ? _companyNameCtrl.text.trim()
            : null,
        permitNumber:
            _accountType == 'tour_guide' &&
                _permitNumberCtrl.text.trim().isNotEmpty
            ? _permitNumberCtrl.text.trim()
            : null,
      );
      if (success && mounted) {
        final navigator = Navigator.of(context);
        // Sign-up succeeded but (with email confirmation on) no session yet —
        // collect the emailed 6-digit code before letting the user in.
        final verified = await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => ChangeNotifierProvider.value(
            value: viewModel,
            child: OtpVerificationSheet(email: _emailCtrl.text.trim()),
          ),
        );
        if (verified == true) {
          navigator.pop(true);
        } else if (mounted) {
          // User dismissed verification — fall back to the sign-in tab.
          _tabController.animateTo(0);
          viewModel.switchMode(AuthMode.signIn);
        }
      }
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailCtrl.text.trim();
    final viewModel = context.read<AuthViewModel>();
    if (email.isEmpty || !email.contains('@')) {
      // Route through AuthViewModel's existing error-state mechanism
      // instead of a SnackBar — this sheet has no Scaffold ancestor of
      // its own (it's modal content), so ScaffoldMessenger.of(context)
      // can attach to the wrong Scaffold underneath and render the
      // SnackBar invisibly behind the sheet. AuthBanner is already
      // rendered inline in this same form and reliably visible.
      viewModel.setForgotPasswordError(context.t('auth.emailFirst'));
      return;
    }
    await viewModel.resetPassword(email);
  }
}

// ─────────────────────────────────────────────────────────────
// _AccountTypeSelector — segmented sign-up account-type picker
// ─────────────────────────────────────────────────────────────

/// Segmented selector for the sign-up account type (user / company / guide).
class _AccountTypeSelector extends StatelessWidget {
  const _AccountTypeSelector({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <(String, IconData, String)>[
      ('user', Icons.person_outline, context.t('auth.accountTypeUser')),
      (
        'company',
        Icons.apartment_rounded,
        context.t('auth.accountTypeCompany'),
      ),
      (
        'tour_guide',
        Icons.badge_outlined,
        context.t('auth.accountTypeTourGuide'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            context.t('auth.accountType'),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _AccountTypeChip(
                  icon: options[i].$2,
                  label: options[i].$3,
                  selected: value == options[i].$1,
                  onTap: () => onChanged(options[i].$1),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// _AccountTypeChip — single tappable account-type option
// ─────────────────────────────────────────────────────────────

class _AccountTypeChip extends StatelessWidget {
  const _AccountTypeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [AppColors.fuchsia, AppColors.fuchsiaDark],
                )
              : null,
          color: selected ? null : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : AppColors.secondaryText,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.secondaryText,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
