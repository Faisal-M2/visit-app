import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/theme/app_typography.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/features/account/view/account_view.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';

// ─────────────────────────────────────────────────────────────
// AppBarLocationButton — pill-shaped region/location selector
// ─────────────────────────────────────────────────────────────

/// Pill-shaped location button in [VisitTopAppBar]'s title row.
/// Shows the selected region name (collapses to a place icon when
/// space is tight) and opens the region picker when tapped.
class AppBarLocationButton extends StatelessWidget {
  const AppBarLocationButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppTypography.fontFamilyFor(context.localeCode);
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.primaryText,
      fontFamily: fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w700,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 78;
        final borderRadius = BorderRadius.circular(18);

        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: label,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                borderRadius: borderRadius,
                child: Container(
                  height: 34,
                  width: isCompact ? 38 : null,
                  constraints: isCompact
                      ? null
                      : BoxConstraints(maxWidth: constraints.maxWidth),
                  padding: EdgeInsets.symmetric(horizontal: isCompact ? 0 : 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: isCompact
                      ? const Center(
                          child: Icon(
                            Icons.place_outlined,
                            size: 17,
                            color: AppColors.gold,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              size: 16,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: labelStyle,
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// AppBarProfileButton — avatar / sign-in entry point
// ─────────────────────────────────────────────────────────────

/// Avatar / profile button in the top app bar.
/// Shows a gradient circle with the user's initial when signed in,
/// or a plain person icon for guests. Tapping always opens the Account screen.
class AppBarProfileButton extends StatelessWidget {
  const AppBarProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (auth.isAuthenticated) {
      final initial = auth.currentUserDisplayName.substring(0, 1).toUpperCase();
      return GestureDetector(
        onTap: () => _openAccount(context),
        child: Container(
          width: 32,
          height: 32,
          margin: const EdgeInsetsDirectional.only(end: 4),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.fuchsia, AppColors.blue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      );
    }

    return AppBarIcon(
      icon: Icons.person_outline_rounded,
      onPressed: () => _openAccount(context),
    );
  }

  void _openAccount(BuildContext context) {
    final auth = context.read<AuthViewModel>();
    if (auth.isAuthenticated) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text(context.t('account.title')),
              backgroundColor: AppColors.background,
              leading: const BackButton(),
            ),
            body: const AccountView(),
          ),
        ),
      );
    } else {
      AuthScreen.push(context);
    }
  }
}
