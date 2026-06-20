import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/deals/view/deals_view.dart';
import 'package:visit_app/features/visit_card/viewmodel/visit_card_viewmodel.dart';
import 'package:visit_app/features/visit_card/widgets/visit_card_offer_card.dart';

/// Visit Card dedicated landing page.
/// Explains the card benefits, timeline steps, handles authentication checks,
/// waiting list subscription, and displays simulated active card states and
/// partner discounts.
class VisitCardView extends StatefulWidget {
  const VisitCardView({super.key});

  static Route<void> route() {
    return MaterialPageRoute(builder: (_) => const VisitCardView());
  }

  @override
  State<VisitCardView> createState() => _VisitCardViewState();
}

class _VisitCardViewState extends State<VisitCardView> {
  // Deep indigo navy of the Card Photo backdrop
  static const Color _photoNavy = Color(0xFF20266A);
  // Muted sage-teal CTA from the brand artwork
  static const Color _ctaTeal = Color(0xFF5E8C8C);
  // Crenellation SVG aspect ratio
  static const double _crenelAspect = 958.14392 / 62.014664;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthViewModel>();
      final locale = context.locale.languageCode;
      context.read<VisitCardViewModel>().init(auth.currentUserId, locale);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final visitCardViewModel = context.watch<VisitCardViewModel>();
    final userId = authViewModel.currentUserId;
    final locale = context.locale.languageCode;

    // Dynamically sync status if auth state changed (e.g. guest signed in)
    if (visitCardViewModel.isGuest != (userId == null)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        visitCardViewModel.init(userId, locale);
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          context.t('visitCard.title'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: const BackButton(),
      ),
      body: visitCardViewModel.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.fuchsia),
            )
          : visitCardViewModel.hasError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.brandRed,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      visitCardViewModel.errorMessage ??
                          context.t('errors.generic'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => visitCardViewModel.init(userId, locale),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.fuchsia,
                      ),
                      child: Text(context.t('common.retry')),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Crenellated Hero Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AspectRatio(
                          aspectRatio: _crenelAspect,
                          child: SvgPicture.asset(
                            'assets/images/patterns/path3.svg',
                            fit: BoxFit.fill,
                            colorFilter: const ColorFilter.mode(
                              _photoNavy,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(24),
                          ),
                          child: AspectRatio(
                            aspectRatio: 0.95,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                const ColoredBox(color: _photoNavy),
                                Image.asset(
                                  'assets/images/Card Photo.jpg.jpeg',
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                ),
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.center,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x0020266A),
                                        Color(0xCC20266A),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 22,
                                  right: 22,
                                  bottom: 32,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        context.t('visitCard.heroTitle'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        context.t('visitCard.heroSubtitle'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFC9D2E8),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Core Content Container
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 2. Short Explanation
                        Text(
                          context.t('visitCard.description'),
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 15.5,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // 3. Benefits Section
                        Text(
                          context.t('visitCard.benefitsTitle'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _BenefitTile(
                          icon: Icons.local_offer_outlined,
                          title: context.t('visitCard.benefit1Title'),
                          desc: context.t('visitCard.benefit1Desc'),
                        ),
                        const SizedBox(height: 12),
                        _BenefitTile(
                          icon: Icons.stars_outlined,
                          title: context.t('visitCard.benefit2Title'),
                          desc: context.t('visitCard.benefit2Desc'),
                        ),
                        const SizedBox(height: 12),
                        _BenefitTile(
                          icon: Icons.flash_on_outlined,
                          title: context.t('visitCard.benefit3Title'),
                          desc: context.t('visitCard.benefit3Desc'),
                        ),
                        const SizedBox(height: 32),

                        // 4. "How it Works" Section
                        Text(
                          context.t('visitCard.howItWorksTitle'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _StepItem(
                          number: "1",
                          title: context.t('visitCard.step1Title'),
                          desc: context.t('visitCard.step1Desc'),
                          isLast: false,
                        ),
                        _StepItem(
                          number: "2",
                          title: context.t('visitCard.step2Title'),
                          desc: context.t('visitCard.step2Desc'),
                          isLast: false,
                        ),
                        _StepItem(
                          number: "3",
                          title: context.t('visitCard.step3Title'),
                          desc: context.t('visitCard.step3Desc'),
                          isLast: false,
                        ),
                        _StepItem(
                          number: "4",
                          title: context.t('visitCard.step4Title'),
                          desc: context.t('visitCard.step4Desc'),
                          isLast: true,
                        ),
                        const SizedBox(height: 16),

                        // 5. Acquisition / Journey Box
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (visitCardViewModel.isGuest) ...[
                                // Guest State
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  color: AppColors.blue,
                                  size: 36,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  context.t('visitCard.guestMessage'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13.5,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                FilledButton(
                                  onPressed: () => AuthScreen.push(context),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.fuchsia,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    context.t('visitCard.guestCta'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                ),
                              ] else if (!visitCardViewModel.isCardActive) ...[
                                // Signed-in without card
                                if (visitCardViewModel.isOnWaitingList) ...[
                                  // Joined Waitlist
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: Color(0xFF8BC34A),
                                    size: 40,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    context.t('visitCard.waitlistSuccess'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.bold,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    context.t('visitCard.waitlistMessage'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ] else ...[
                                  // Not joined waitlist yet
                                  const Icon(
                                    Icons.hourglass_empty_rounded,
                                    color: AppColors.gold,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    context.t('visitCard.notIssuedMessage'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    context.t('visitCard.waitlistMessage'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  FilledButton(
                                    onPressed:
                                        visitCardViewModel.isJoiningWaitlist
                                        ? null
                                        : () async {
                                            final ok = await visitCardViewModel
                                                .joinWaitingList();
                                            if (!ok && context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    context.t(
                                                      'errors.genericTryAgain',
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _ctaTeal,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: visitCardViewModel.isJoiningWaitlist
                                        ? const SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            context.t('visitCard.waitlistCta'),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.5,
                                            ),
                                          ),
                                  ),
                                ],
                              ] else ...[
                                _ActiveCardWidget(
                                  cardNumber:
                                      visitCardViewModel.cardNumber ?? "",
                                  userName:
                                      authViewModel.currentUserDisplayName,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  context.t('visitCard.activeMessage'),
                                  style: const TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                FilledButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const DealsView(),
                                      ),
                                    );
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.fuchsia,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.local_offer_outlined,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        context.t('deals.title'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              // Developer Simulation Controls (Visible only when signed in)
                              if (!visitCardViewModel.isGuest) ...[
                                const SizedBox(height: 16),
                                const Divider(color: AppColors.border),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.t('visitCard.simulateCard'),
                                      style: const TextStyle(
                                        color: AppColors.mutedText,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                    Switch.adaptive(
                                      value: visitCardViewModel.isCardActive,
                                      activeTrackColor: AppColors.blue,
                                      onChanged:
                                          visitCardViewModel
                                              .isUpdatingActivation
                                          ? null
                                          : (val) => visitCardViewModel
                                                .simulateActivation(val),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 36),

                        // 6. Offers Section
                        Text(
                          context.t('visitCard.offersTitle'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (visitCardViewModel.offers.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              context.t('visitCard.offersEmpty'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 14,
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: visitCardViewModel.offers.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final offer = visitCardViewModel.offers[index];
                              return VisitCardOfferCard(item: offer);
                            },
                          ),
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Private Helper Widgets
// ─────────────────────────────────────────────────────────────

class _BenefitTile extends StatelessWidget {
  const _BenefitTile({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.fuchsia.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.blue, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.number,
    required this.title,
    required this.desc,
    required this.isLast,
  });

  final String number;
  final String title;
  final String desc;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.fuchsia,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ),
            if (!isLast)
              Container(width: 2, height: 44, color: AppColors.border),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActiveCardWidget extends StatelessWidget {
  const _ActiveCardWidget({required this.cardNumber, required this.userName});

  final String cardNumber;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(
          0xFF1B2352,
        ), // Deep navy blue matching the photo card
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: const Color(0xFF2A3674), // Premium dark border highlight
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Arches/heritage silhouette pattern ribbon at the bottom of the card
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: 0.35,
                child: Image.asset(
                  'assets/images/patterns/undertheimage.png',
                  fit: BoxFit.fitWidth,
                  color: const Color(
                    0xFF73A2A9,
                  ), // Light cyan/blue brand color tint
                  colorBlendMode: BlendMode.srcIn,
                ),
              ),
            ),

            // Centered Logo "روح الشرقية / VISIT SHARQIA"
            Center(
              child: Image.asset(
                'assets/logos/Logo.png',
                height: 48,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Text(
                  context.t('visitCard.logoText'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            // Top-right Active status badge
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF5C8039).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF5C8039),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  context.t('visitCard.status.active'),
                  style: const TextStyle(
                    color: Color(0xFF8BC34A),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Bottom-left Card info (Card number and user display name)
            Positioned(
              bottom: 16,
              left: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    cardNumber,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    userName.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            // Bottom-right QR code
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
