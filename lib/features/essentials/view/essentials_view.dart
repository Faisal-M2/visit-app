import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:visit_app/features/essentials/widgets/contact_sheet.dart';
import 'package:visit_app/features/essentials/widgets/essentials_detail_page.dart';
import 'package:visit_app/features/essentials/widgets/essentials_item.dart';
import 'package:visit_app/features/essentials/widgets/essentials_launcher.dart';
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
              EssentialsSection(
                title: context.t('essentials.importantContacts'),
                items: [
                  EssentialsItem(
                    icon: Icons.health_and_safety_outlined,
                    label: context.t('essentials.emergency'),
                    onTap: () => _showEmergencySheet(context),
                  ),
                  EssentialsItem(
                    icon: Icons.support_agent_outlined,
                    label: context.t('essentials.tourismCallCenter'),
                    onTap: () => _showTourismSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              EssentialsSection(
                title: context.t('essentials.usefulTools'),
                items: [
                  EssentialsItem(
                    icon: Icons.confirmation_number_outlined,
                    label: context.t('essentials.ticketsBooking'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          backgroundColor: AppColors.background,
                          appBar: EssentialsDetailAppBar(
                            title: context.t('essentials.ticketsBooking'),
                          ),
                          body: const TicketWalletView(),
                        ),
                      ),
                    ),
                  ),
                  EssentialsItem(
                    icon: Icons.public_rounded,
                    label: context.t('essentials.usefulApps'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.usefulApps'),
                      intro: context.t('essentials.usefulAppsIntro'),
                      links: [
                        EssentialsLink(
                          icon: Icons.travel_explore_rounded,
                          title: context.t('essentials.visitSaudi'),
                          subtitle: context.t('essentials.visitSaudiSubtitle'),
                          url: 'https://www.visitsaudi.com',
                        ),
                        EssentialsLink(
                          icon: Icons.mosque_outlined,
                          title: context.t('essentials.nusuk'),
                          subtitle: context.t('essentials.nusukSubtitle'),
                          url: 'https://www.nusuk.sa',
                        ),
                        EssentialsLink(
                          icon: Icons.verified_user_outlined,
                          title: context.t('essentials.tawakkalna'),
                          subtitle: context.t('essentials.tawakkalnaSubtitle'),
                          url: 'https://ta.sdaia.gov.sa',
                        ),
                        EssentialsLink(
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
              EssentialsSection(
                title: context.t('essentials.information'),
                items: [
                  EssentialsItem(
                    icon: Icons.explore_outlined,
                    label: context.t('essentials.travelGuides'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.travelGuides'),
                      intro: context.t('essentials.travelGuidesIntro'),
                      links: [
                        EssentialsLink(
                          icon: Icons.place_outlined,
                          title: context.t('essentials.easternGuide'),
                          subtitle: context.t(
                            'essentials.easternGuideSubtitle',
                          ),
                          url:
                              'https://www.visitsaudi.com/en/see-do/destinations/eastern-province',
                        ),
                        EssentialsLink(
                          icon: Icons.route_outlined,
                          title: context.t('essentials.roadTrips'),
                          subtitle: context.t('essentials.roadTripsSubtitle'),
                          url:
                              'https://www.visitsaudi.com/content/dam/saudi-tourism/media/guides/saudi-series-travel-english.pdf',
                        ),
                        EssentialsLink(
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
                  EssentialsItem(
                    icon: Icons.phone_iphone_rounded,
                    label: context.t('essentials.phoneSharqia'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.phoneSharqia'),
                      intro: context.t('essentials.phoneSharqiaIntro'),
                      links: [
                        EssentialsLink(
                          icon: Icons.sim_card_outlined,
                          title: context.t('essentials.stc'),
                          subtitle: context.t('essentials.stcSubtitle'),
                          url: 'https://www.stc.com.sa',
                        ),
                        EssentialsLink(
                          icon: Icons.sim_card_outlined,
                          title: context.t('essentials.mobily'),
                          subtitle: context.t('essentials.mobilySubtitle'),
                          url: 'https://www.mobily.com.sa',
                        ),
                        EssentialsLink(
                          icon: Icons.sim_card_outlined,
                          title: context.t('essentials.zain'),
                          subtitle: context.t('essentials.zainSubtitle'),
                          url: 'https://sa.zain.com',
                        ),
                      ],
                    ),
                  ),
                  EssentialsItem(
                    icon: Icons.wb_sunny_outlined,
                    label: context.t('essentials.weatherSharqia'),
                    onTap: () => _openDetailPage(
                      context,
                      title: context.t('essentials.weatherSharqia'),
                      intro: context.t('essentials.weatherSharqiaIntro'),
                      links: [
                        EssentialsLink(
                          icon: Icons.cloud_queue_outlined,
                          title: context.t('essentials.ncm'),
                          subtitle: context.t('essentials.ncmSubtitle'),
                          url: 'https://beta.ncm.gov.sa/en',
                        ),
                        EssentialsLink(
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
      builder: (_) => ContactSheet(
        title: context.t('essentials.emergency'),
        body: context.t('essentials.emergencyBody'),
        primaryLabel: context.t('essentials.call911'),
        primaryIcon: Icons.call_rounded,
        onPrimaryTap: () => launchEssentialsUri(context, 'tel:911'),
        extraActions: [
          ContactAction(
            label: context.t('essentials.ambulance997'),
            icon: Icons.medical_services_outlined,
            onTap: () => launchEssentialsUri(context, 'tel:997'),
          ),
          ContactAction(
            label: context.t('essentials.civilDefense998'),
            icon: Icons.local_fire_department_outlined,
            onTap: () => launchEssentialsUri(context, 'tel:998'),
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
      builder: (_) => ContactSheet(
        title: context.t('essentials.tourismCallCenter'),
        body: context.t('essentials.tourismBody'),
        primaryLabel: context.t('essentials.call930'),
        primaryIcon: Icons.call_rounded,
        onPrimaryTap: () => launchEssentialsUri(context, 'tel:930'),
        extraActions: [
          ContactAction(
            label: context.t('essentials.openMinistry'),
            icon: Icons.open_in_new_rounded,
            onTap: () => launchEssentialsUri(context, 'https://www.mt.gov.sa/'),
          ),
        ],
      ),
    );
  }

  static void _openDetailPage(
    BuildContext context, {
    required String title,
    required String intro,
    required List<EssentialsLink> links,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            EssentialsDetailPage(title: title, intro: intro, links: links),
      ),
    );
  }
}
