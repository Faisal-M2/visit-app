import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/tickets/view/ticket_scanner_role_view.dart';
import 'package:visit_app/features/tickets/view/ticket_wallet_view.dart';

class EssentialsView extends StatelessWidget {
  const EssentialsView({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthViewModel>().isTicketScanner) {
      return const TicketScannerRoleView();
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                context.t('essentials.title'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.t('essentials.subtitle'),
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 30),
              _EssentialsSection(
                title: context.t('essentials.importantContacts'),
                items: [
                  _EssentialsItem(
                    icon: Icons.health_and_safety_outlined,
                    label: context.t('essentials.emergency'),
                    onTap: () => _showEmergencySheet(context),
                  ),
                  _EssentialsItem(
                    icon: Icons.support_agent_outlined,
                    label: context.t('essentials.tourismCallCenter'),
                    onTap: () => _showTourismSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              _EssentialsSection(
                title: context.t('essentials.usefulTools'),
                items: [
                  _EssentialsItem(
                    icon: Icons.confirmation_number_outlined,
                    label: context.t('essentials.ticketsBooking'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          backgroundColor: AppColors.background,
                          appBar: _EssentialsDetailAppBar(
                            title: context.t('essentials.ticketsBooking'),
                          ),
                          body: const TicketWalletView(),
                        ),
                      ),
                    ),
                  ),
                  _EssentialsItem(
                    icon: Icons.public_rounded,
                    label: context.t('essentials.usefulApps'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.usefulApps'),
                      intro: context.t('essentials.usefulAppsIntro'),
                      links: [
                        _EssentialsLink(
                          icon: Icons.travel_explore_rounded,
                          title: context.t('essentials.visitSaudi'),
                          subtitle: context.t('essentials.visitSaudiSubtitle'),
                          url: 'https://www.visitsaudi.com',
                        ),
                        _EssentialsLink(
                          icon: Icons.mosque_outlined,
                          title: context.t('essentials.nusuk'),
                          subtitle: context.t('essentials.nusukSubtitle'),
                          url: 'https://www.nusuk.sa',
                        ),
                        _EssentialsLink(
                          icon: Icons.verified_user_outlined,
                          title: context.t('essentials.tawakkalna'),
                          subtitle: context.t('essentials.tawakkalnaSubtitle'),
                          url: 'https://ta.sdaia.gov.sa',
                        ),
                        _EssentialsLink(
                          icon: Icons.cloud_outlined,
                          title: context.t('essentials.anwaa'),
                          subtitle: context.t('essentials.anwaaSubtitle'),
                          url: 'https://beta.ncm.gov.sa/en',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              _EssentialsSection(
                title: context.t('essentials.information'),
                items: [
                  _EssentialsItem(
                    icon: Icons.explore_outlined,
                    label: context.t('essentials.travelGuides'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.travelGuides'),
                      intro: context.t('essentials.travelGuidesIntro'),
                      links: [
                        _EssentialsLink(
                          icon: Icons.place_outlined,
                          title: context.t('essentials.easternGuide'),
                          subtitle: context.t(
                            'essentials.easternGuideSubtitle',
                          ),
                          url:
                              'https://www.visitsaudi.com/en/see-do/destinations/eastern-province',
                        ),
                        _EssentialsLink(
                          icon: Icons.route_outlined,
                          title: context.t('essentials.roadTrips'),
                          subtitle: context.t('essentials.roadTripsSubtitle'),
                          url:
                              'https://www.visitsaudi.com/content/dam/saudi-tourism/media/guides/saudi-series-travel-english.pdf',
                        ),
                        _EssentialsLink(
                          icon: Icons.info_outline_rounded,
                          title: context.t('essentials.tourismPortal'),
                          subtitle: context.t(
                            'essentials.tourismPortalSubtitle',
                          ),
                          url: 'https://www.visitsaudi.com',
                        ),
                      ],
                    ),
                  ),
                  _EssentialsItem(
                    icon: Icons.phone_iphone_rounded,
                    label: context.t('essentials.phoneSharqia'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.phoneSharqia'),
                      intro: context.t('essentials.phoneSharqiaIntro'),
                      links: [
                        _EssentialsLink(
                          icon: Icons.sim_card_outlined,
                          title: context.t('essentials.stc'),
                          subtitle: context.t('essentials.stcSubtitle'),
                          url: 'https://www.stc.com.sa',
                        ),
                        _EssentialsLink(
                          icon: Icons.sim_card_outlined,
                          title: context.t('essentials.mobily'),
                          subtitle: context.t('essentials.mobilySubtitle'),
                          url: 'https://www.mobily.com.sa',
                        ),
                        _EssentialsLink(
                          icon: Icons.sim_card_outlined,
                          title: context.t('essentials.zain'),
                          subtitle: context.t('essentials.zainSubtitle'),
                          url: 'https://sa.zain.com',
                        ),
                      ],
                    ),
                  ),
                  _EssentialsItem(
                    icon: Icons.wb_sunny_outlined,
                    label: context.t('essentials.weatherSharqia'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.weatherSharqia'),
                      intro: context.t('essentials.weatherSharqiaIntro'),
                      links: [
                        _EssentialsLink(
                          icon: Icons.cloud_queue_outlined,
                          title: context.t('essentials.ncm'),
                          subtitle: context.t('essentials.ncmSubtitle'),
                          url: 'https://beta.ncm.gov.sa/en',
                        ),
                        _EssentialsLink(
                          icon: Icons.map_outlined,
                          title: context.t('essentials.meteo'),
                          subtitle: context.t('essentials.meteoSubtitle'),
                          url: 'https://meteo.ncm.gov.sa/en/',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }

  static void _showEmergencySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ContactSheet(
        title: context.t('essentials.emergency'),
        body: context.t('essentials.emergencyBody'),
        primaryLabel: context.t('essentials.call911'),
        primaryIcon: Icons.call_rounded,
        onPrimaryTap: () => _launchUri(context, 'tel:911'),
        extraActions: [
          _ContactAction(
            label: context.t('essentials.ambulance997'),
            icon: Icons.medical_services_outlined,
            onTap: () => _launchUri(context, 'tel:997'),
          ),
          _ContactAction(
            label: context.t('essentials.civilDefense998'),
            icon: Icons.local_fire_department_outlined,
            onTap: () => _launchUri(context, 'tel:998'),
          ),
        ],
      ),
    );
  }

  static void _showTourismSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ContactSheet(
        title: context.t('essentials.tourismCallCenter'),
        body: context.t('essentials.tourismBody'),
        primaryLabel: context.t('essentials.call930'),
        primaryIcon: Icons.call_rounded,
        onPrimaryTap: () => _launchUri(context, 'tel:930'),
        extraActions: [
          _ContactAction(
            label: context.t('essentials.openMinistry'),
            icon: Icons.open_in_new_rounded,
            onTap: () => _launchUri(context, 'https://www.mt.gov.sa/'),
          ),
        ],
      ),
    );
  }

  static void _openDetailPage(
    BuildContext context, {
    required String title,
    required String intro,
    required List<_EssentialsLink> links,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            _EssentialsDetailPage(title: title, intro: intro, links: links),
      ),
    );
  }

  static Future<void> _launchUri(BuildContext context, String value) async {
    final uri = Uri.parse(value);
    final messenger = ScaffoldMessenger.of(context);
    final targetLabel = uri.scheme == 'tel'
        ? value.replaceFirst('tel:', '')
        : context.t('common.link');
    final errorMessage = context.t(
      'errors.openLink',
      namedArgs: {'target': targetLabel},
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }
}

class _EssentialsSection extends StatelessWidget {
  const _EssentialsSection({required this.title, required this.items});

  final String title;
  final List<_EssentialsItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                items[index],
                if (index != items.length - 1)
                  const Divider(
                    color: AppColors.border,
                    height: 1,
                    indent: 56,
                    endIndent: 16,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EssentialsItem extends StatelessWidget {
  const _EssentialsItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Icon(icon, color: AppColors.fuchsia, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back_ios_new_rounded
                    : Icons.arrow_forward_ios_rounded,
                color: AppColors.fuchsia,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactSheet extends StatelessWidget {
  const _ContactSheet({
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimaryTap,
    required this.extraActions,
  });

  final String title;
  final String body;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimaryTap;
  final List<_ContactAction> extraActions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(
                color: AppColors.secondaryText,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onPrimaryTap,
                icon: Icon(primaryIcon),
                label: Text(primaryLabel),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.fuchsia,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final action in extraActions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: action.onTap,
                    icon: Icon(action.icon),
                    label: Text(action.label),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryText,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ContactAction {
  const _ContactAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _EssentialsDetailPage extends StatelessWidget {
  const _EssentialsDetailPage({
    required this.title,
    required this.intro,
    required this.links,
  });

  final String title;
  final String intro;
  final List<_EssentialsLink> links;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _EssentialsDetailAppBar(title: title),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          Text(
            intro,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (var index = 0; index < links.length; index++) ...[
                  _EssentialsLinkTile(link: links[index]),
                  if (index != links.length - 1)
                    const Divider(
                      color: AppColors.border,
                      height: 1,
                      indent: 56,
                      endIndent: 16,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EssentialsDetailAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _EssentialsDetailAppBar({required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}

class _EssentialsLink {
  const _EssentialsLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String url;
}

class _EssentialsLinkTile extends StatelessWidget {
  const _EssentialsLinkTile({required this.link});

  final _EssentialsLink link;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => EssentialsView._launchUri(context, link.url),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(link.icon, color: AppColors.fuchsia, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.title,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      link.subtitle,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.open_in_new_rounded,
                color: AppColors.mutedText,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
