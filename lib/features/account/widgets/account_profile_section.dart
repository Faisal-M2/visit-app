import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/section_label.dart';
import 'package:visit_app/features/account/widgets/account_tile.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';

/// Signed-in profile panel for the account page: avatar/name card followed
/// by tickets, settings, and account-action tiles. Navigation, sign-out, and
/// account deletion are delegated to the owning view via callbacks.
class AccountProfileSection extends StatelessWidget {
  const AccountProfileSection({
    super.key,
    required this.vm,
    required this.onOpenTickets,
    required this.onOpenGamification,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  final AuthViewModel vm;

  /// Invoked when the user taps the "My tickets" tile.
  final VoidCallback onOpenTickets;

  /// Invoked when the user taps the "Missions & Rewards" tile.
  final VoidCallback onOpenGamification;

  /// Invoked when the user taps the sign-out tile.
  final VoidCallback onSignOut;

  /// Invoked when the user taps the delete-account tile.
  final VoidCallback onDeleteAccount;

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
                  style: accountSectionLabelStyle,
                ),
                const SizedBox(height: 12),
                AccountTile(
                  icon: Icons.confirmation_number_outlined,
                  label: context.t('account.myTickets'),
                  onTap: onOpenTickets,
                ),
                const SizedBox(height: 24),
                SectionLabel(
                  context.t('gamification.title').toUpperCase(),
                  style: accountSectionLabelStyle,
                ),
                const SizedBox(height: 12),
                AccountTile(
                  icon: Icons.emoji_events_outlined,
                  label: context.t('gamification.title'),
                  onTap: onOpenGamification,
                ),
                const SizedBox(height: 24),
                SectionLabel(
                  context.t('account.settings').toUpperCase(),
                  style: accountSectionLabelStyle,
                ),
                const SizedBox(height: 12),
                AccountTile(
                  icon: Icons.notifications_outlined,
                  label: context.t('account.notifications'),
                  onTap: () {},
                ),
                AccountTile(
                  icon: Icons.language_rounded,
                  label: context.t('account.language'),
                  onTap: () {},
                ),
                AccountTile(
                  icon: Icons.help_outline_rounded,
                  label: context.t('account.help'),
                  onTap: () {},
                ),
                AccountTile(
                  icon: Icons.privacy_tip_outlined,
                  label: context.t('common.privacyPolicy'),
                  onTap: () {},
                ),
                const SizedBox(height: 24),
                SectionLabel(
                  context.t('account.title').toUpperCase(),
                  style: accountSectionLabelStyle,
                ),
                const SizedBox(height: 12),
                AccountTile(
                  icon: Icons.logout_rounded,
                  label: context.t('common.signOut'),
                  onTap: onSignOut,
                ),
                AccountTile(
                  icon: Icons.delete_forever_outlined,
                  label: context.t('account.deleteTitle'),
                  labelColor: AppColors.fuchsia,
                  iconColor: AppColors.fuchsia,
                  onTap: onDeleteAccount,
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
