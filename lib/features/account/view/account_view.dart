import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/section_label.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/tickets/view/ticket_scanner_role_view.dart';
import 'package:visit_app/features/tickets/view/ticket_wallet_view.dart'
    show TicketWalletView;

class AccountView extends StatelessWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    if (!vm.isAuthenticated) {
      return _GuestAccountView();
    }

    if (vm.isTicketScanner) {
      return const TicketScannerRoleView();
    }

    return _AuthenticatedAccountView(vm: vm);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Guest view
// ─────────────────────────────────────────────────────────────────────────────

class _GuestAccountView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Text(
              context.t('account.title'),
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.fuchsia, AppColors.blue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  context.t('account.guestHeadline'),
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  context.t('account.guestBody'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.secondaryText, height: 1.5),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => AuthScreen.push(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.fuchsia,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      context.t('auth.signInCreate'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.t('auth.freeMinute'),
                  style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Authenticated view
// ─────────────────────────────────────────────────────────────────────────────

class _AuthenticatedAccountView extends StatelessWidget {
  const _AuthenticatedAccountView({required this.vm});

  final AuthViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('account.title'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
                // Avatar + name card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.fuchsia, AppColors.blue],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            vm.currentUserDisplayName
                                .substring(0, 1)
                                .toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vm.currentUserDisplayName,
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                            if (vm.currentUserEmail != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                vm.currentUserEmail!,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SectionLabel(
                  context.t('account.myTickets').toUpperCase(),
                  style: _accountSectionLabelStyle,
                ),
                const SizedBox(height: 12),
                _AccountTile(
                  icon: Icons.confirmation_number_outlined,
                  label: context.t('account.myTickets'),
                  onTap: () => _openTicketsPage(context),
                ),
                const SizedBox(height: 24),
                SectionLabel(
                  context.t('account.settings').toUpperCase(),
                  style: _accountSectionLabelStyle,
                ),
                const SizedBox(height: 12),
                _AccountTile(
                  icon: Icons.notifications_outlined,
                  label: context.t('account.notifications'),
                  onTap: () {},
                ),
                _AccountTile(
                  icon: Icons.language_rounded,
                  label: context.t('account.language'),
                  onTap: () {},
                ),
                _AccountTile(
                  icon: Icons.help_outline_rounded,
                  label: context.t('account.help'),
                  onTap: () {},
                ),
                _AccountTile(
                  icon: Icons.privacy_tip_outlined,
                  label: context.t('common.privacyPolicy'),
                  onTap: () {},
                ),
                const SizedBox(height: 24),
                SectionLabel(
                  context.t('account.title').toUpperCase(),
                  style: _accountSectionLabelStyle,
                ),
                const SizedBox(height: 12),
                _AccountTile(
                  icon: Icons.logout_rounded,
                  label: context.t('common.signOut'),
                  onTap: () => _confirmSignOut(context),
                ),
                _AccountTile(
                  icon: Icons.delete_forever_outlined,
                  label: context.t('account.deleteTitle'),
                  labelColor: AppColors.fuchsia,
                  iconColor: AppColors.fuchsia,
                  onTap: () => _confirmDeleteAccount(context),
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openTicketsPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(context.t('account.myTickets')),
            backgroundColor: AppColors.background,
            leading: const BackButton(),
          ),
          body: const TicketWalletView(),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: context.t('account.signOutTitle'),
        body: context.t('account.signOutBody'),
        confirmLabel: context.t('common.signOut'),
        isDestructive: false,
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthViewModel>().signOut();
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: context.t('account.deleteTitle'),
        body: context.t('account.deleteBody'),
        confirmLabel: context.t('account.deleteConfirm'),
        isDestructive: true,
      ),
    );
    if (confirmed == true && context.mounted) {
      final success = await context.read<AuthViewModel>().deleteAccount();
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t('account.deleteSuccess'))),
        );
      }
    }
  }
}

/// Style for the small uppercase section labels on the account page.
const TextStyle _accountSectionLabelStyle = TextStyle(
  color: AppColors.mutedText,
  fontSize: 11,
  fontWeight: FontWeight.w800,
  letterSpacing: 1.2,
);

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? labelColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? AppColors.secondaryText, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: labelColor ?? AppColors.primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.arrow_back_ios_new_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: iconColor ?? AppColors.mutedText,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.isDestructive,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.primaryText,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Text(
        body,
        style: const TextStyle(color: AppColors.secondaryText, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            context.t('common.cancel'),
            style: const TextStyle(color: AppColors.secondaryText),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: isDestructive ? AppColors.fuchsia : AppColors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Text(
            confirmLabel,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
