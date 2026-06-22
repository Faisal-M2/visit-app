import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/account/widgets/account_guest_section.dart';
import 'package:visit_app/features/account/widgets/account_profile_section.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/tickets/view/ticket_scanner_role_view.dart';
import 'package:visit_app/features/tickets/view/ticket_wallet_view.dart'
    show TicketWalletView;
import 'package:visit_app/features/gamification/view/gamification_view.dart'
    as visit_app_gamification;

// ─────────────────────────────────────────────────────────────────────────────
// Account view
// ─────────────────────────────────────────────────────────────────────────────

class AccountView extends StatelessWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    if (!vm.isAuthenticated) {
      return AccountGuestSection(onSignIn: () => AuthScreen.push(context));
    }

    if (vm.isTicketScanner) {
      return const TicketScannerRoleView();
    }

    return AccountProfileSection(
      vm: vm,
      onOpenTickets: () => _openTicketsPage(context),
      onOpenGamification: () => _openGamificationPage(context),
      onSignOut: () => _confirmSignOut(context),
      onDeleteAccount: () => _confirmDeleteAccount(context),
    );
  }

  void _openGamificationPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const visit_app_gamification.GamificationView(),
      ),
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

// ─────────────────────────────────────────────────────────────────────────────
// Confirm dialog
// ─────────────────────────────────────────────────────────────────────────────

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
