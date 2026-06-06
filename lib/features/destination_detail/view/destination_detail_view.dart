import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' show Share;
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/data/services/visit_content_service.dart';
import 'package:visit_app/features/ai_concierge/view/ai_concierge_view.dart';
import 'package:visit_app/features/ai_concierge/viewmodel/ai_concierge_viewmodel.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/destination_detail/widgets/action_pill_row.dart';
import 'package:visit_app/features/destination_detail/widgets/ai_concierge_hint.dart';
import 'package:visit_app/features/destination_detail/widgets/booking_sticky_bar.dart';
import 'package:visit_app/features/destination_detail/widgets/destination_info_section.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/main_tabs/viewmodel/main_tabs_viewmodel.dart';
import 'package:visit_app/features/payments/view/moyasar_checkout_view.dart';
import 'package:visit_app/features/search/view/search_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';
import 'package:visit_app/features/trip/model/trip_cart_adapter.dart';
import 'package:visit_app/features/trip/viewmodel/trip_viewmodel.dart';

class DestinationDetailView extends StatefulWidget {
  const DestinationDetailView({
    super.key,
    required this.destination,
    required this.copy,
  });

  final Destination destination;
  final Map<String, String> copy;

  @override
  State<DestinationDetailView> createState() => _DestinationDetailViewState();
}

class _DestinationDetailViewState extends State<DestinationDetailView> {
  bool _isBooking = false;
  List<DestinationInfoItem> _infoItems = const [];
  String? _loadedInfoLocale;

  String text(String key) => widget.copy[key] ?? '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.localeCode;
    if (_loadedInfoLocale != locale) {
      _loadInfoItems(locale);
    }
  }

  @override
  void didUpdateWidget(covariant DestinationDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.destination.slug != widget.destination.slug) {
      _loadInfoItems(context.localeCode);
    }
  }

  /// Lazily computed once per widget lifecycle.
  late final _tripPlace = destinationToMapPlace(widget.destination);

  @override
  Widget build(BuildContext context) {
    final favViewModel = context.watch<FavoritesViewModel>();
    final isFav = favViewModel.isFavorite(widget.destination.id);
    final tripViewModel = context.watch<TripViewModel>();
    final inTrip = tripViewModel.containsId(widget.destination.id);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        actions: [
          AppBarIcon(
            icon: isFav ? Icons.favorite_rounded : Icons.favorite_border,
            onPressed: () => favViewModel.toggle(widget.destination),
          ),
          AppBarIcon(
            icon: Icons.ios_share_outlined,
            onPressed: _shareDestination,
          ),
          AppBarIcon(
            icon: Icons.search_rounded,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SearchView())),
          ),
          AppBarIcon(
            icon: Icons.headset_mic_outlined,
            onPressed: () => _openAiConcierge(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                automaticallyImplyLeading: false,
                expandedHeight: 356,
                pinned: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: widget.destination.id,
                        child: NetworkImageFill(
                          url: widget.destination.imageUrl,
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xAA000000),
                              Color(0x00000000),
                              AppColors.background,
                            ],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 20,
                        end: 20,
                        bottom: 34,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppColors.gold,
                                  size: 20,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  context.t(
                                    'detail.premiumRated',
                                    namedArgs: {
                                      'rating': widget.destination.rating
                                          .toString(),
                                    },
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.destination.title,
                              style: Theme.of(
                                context,
                              ).textTheme.headlineLarge?.copyWith(fontSize: 38),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 132),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ActionPillRow(
                        gettingThereLabel:
                            text('action.gettingThere').isNotEmpty
                            ? text('action.gettingThere')
                            : context.t('action.gettingThere'),
                        visitWebsiteLabel:
                            text('action.visitWebsite').isNotEmpty
                            ? text('action.visitWebsite')
                            : context.t('action.visitWebsite'),
                        onGettingThere: () => _showGettingThereSheet(context),
                        onVisitWebsite: () => _launchWebsite(context),
                      ),
                      const SizedBox(height: 10),
                      _AddToTripPill(
                        inTrip: inTrip,
                        onTap: () =>
                            _toggleTrip(context, tripViewModel, inTrip),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.destination.description,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 15,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 28),
                      DestinationInfoSection(
                        items: _infoItems,
                        onAction: _openInfoAction,
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: () => _openAiConcierge(context),
                        child: AiConciergeHint(
                          text: text('detail.aiHint').isNotEmpty
                              ? text('detail.aiHint')
                              : context.t('detail.aiHint'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          BookingStickyBar(
            price: widget.destination.price,
            fromLabel: text('detail.from').isNotEmpty
                ? text('detail.from')
                : context.t('detail.from'),
            bookNowLabel: text('detail.bookNow').isNotEmpty
                ? text('detail.bookNow')
                : context.t('detail.bookNow'),
            isBooking: _isBooking,
            onBookNow: () => _bookTicket(context),
          ),
        ],
      ),
    );
  }

  void _toggleTrip(
    BuildContext context,
    TripViewModel tripViewModel,
    bool inTrip,
  ) {
    if (inTrip) {
      tripViewModel.removeById(widget.destination.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('trip.removedFromTrip')),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      tripViewModel.add(_tripPlace);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('trip.addedToTrip')),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showGettingThereSheet(BuildContext context) {
    final destination = widget.destination;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 36),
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
            const Icon(Icons.route_outlined, color: AppColors.blue, size: 28),
            const SizedBox(height: 12),
            Text(
              context.t(
                'detail.gettingTo',
                namedArgs: {'destination': destination.title},
              ),
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.t('detail.gettingThereBody'),
              style: const TextStyle(
                color: AppColors.secondaryText,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _launchMaps('uber', destination.title),
                    icon: const Icon(Icons.local_taxi_outlined),
                    label: Text(context.t('detail.uber')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _launchMaps('careem', destination.title),
                    icon: const Icon(Icons.directions_car_outlined),
                    label: Text(context.t('detail.careem')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: const Color(0xFF1DB954),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _launchMaps('googlemaps', destination.title),
                icon: const Icon(Icons.map_outlined),
                label: Text(context.t('detail.openGoogleMaps')),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchMaps(String app, String destinationName) async {
    final query = context.t(
      'detail.mapsQuery',
      namedArgs: {'destination': destinationName},
    );
    Uri uri;
    switch (app) {
      case 'uber':
        uri = Uri.parse(
          'https://m.uber.com/ul/?action=setPickup&pickup=my_location',
        );
      case 'careem':
        uri = Uri.parse('https://www.careem.com');
      default:
        return _launchGoogleMapsQuery(query);
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.t('errors.openApp'))));
      }
    }
  }

  Future<void> _launchGoogleMapsQuery(String query) async {
    final encoded = Uri.encodeComponent(query);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encoded',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.t('errors.openApp'))));
      }
    }
  }

  Future<void> _launchWebsite(BuildContext context) async {
    final url = widget.destination.websiteUrl;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t('errors.noWebsite'))));
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final openWebsiteError = context.t('errors.openWebsite');
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      messenger.showSnackBar(SnackBar(content: Text(openWebsiteError)));
    }
  }

  Future<void> _shareDestination() async {
    final destination = widget.destination;
    final url = destination.websiteUrl ?? destination.bookingUrl ?? '';
    final message = url.isNotEmpty
        ? '${destination.title} - ${destination.summary}\n$url'
        : '${destination.title} - ${destination.summary}\n${context.t('app.name')}';
    await Share.share(message);
  }

  Future<void> _loadInfoItems(String locale) async {
    _loadedInfoLocale = locale;
    final eventInfoItems = widget.destination.infoItems;
    if (eventInfoItems.isNotEmpty) {
      setState(() => _infoItems = eventInfoItems);
      return;
    }
    try {
      final items = await VisitContentService.instance.getDestinationInfoItems(
        destinationSlug: widget.destination.slug,
        locale: locale,
      );
      if (!mounted) return;
      setState(() => _infoItems = items);
    } catch (_) {
      if (!mounted) return;
      setState(() => _infoItems = const []);
    }
  }

  void _openInfoAction(DestinationInfoItem item) {
    final query = item.actionQuery?.trim();
    if (query == null || query.isEmpty) return;
    _launchGoogleMapsQuery(query);
  }

  void _openAiConcierge(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<AiConciergeViewModel>(),
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(child: const AiConciergeView()),
          ),
        ),
      ),
    );
  }

  Future<void> _bookTicket(BuildContext context) async {
    final ticketViewModel = context.read<TicketWalletViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    if (!ticketViewModel.isAuthenticated) {
      final signedIn = await AuthScreen.push(
        context,
        headline: context.t('detail.signInToBook'),
        subheadline: context.t('detail.signInToBookBody'),
        isRequired: true,
      );
      if (signedIn != true || !context.mounted) return;
      await ticketViewModel.refreshData();
      if (!context.mounted) return;
    }

    if (!ticketViewModel.isAuthenticated) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.t('detail.signInToBookTickets'))),
      );
      return;
    }

    final amountHalalas = _amountHalalas(widget.destination);
    if (amountHalalas <= 0) {
      setState(() => _isBooking = true);
      try {
        final created = await ticketViewModel.createTicketForDestination(
          widget.destination.id,
          title: widget.destination.title,
          imageUrl: widget.destination.imageUrl,
        );
        if (created && context.mounted) {
          final mainTabsViewModel = context.read<MainTabsViewModel>();
          Navigator.of(context).popUntil((route) => route.isFirst);
          mainTabsViewModel.openRoute('tickets');
        }
      } finally {
        if (mounted) setState(() => _isBooking = false);
      }
      return;
    }

    setState(() => _isBooking = true);
    try {
      final success = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MoyasarCheckoutView(
            args: PaymentCheckoutArgs(
              destination: widget.destination,
              amountHalalas: amountHalalas,
              description: context.t(
                'detail.ticketDescription',
                namedArgs: {'destination': widget.destination.title},
              ),
              currencyCode: widget.destination.currencyCode,
              metadata: {
                'destination_id': widget.destination.id,
                'destination_slug': widget.destination.slug,
                'destination_title': widget.destination.title,
                'product_type': 'ticket',
              },
            ),
          ),
        ),
      );
      if (success == true && context.mounted) {
        await ticketViewModel.refreshData(bypassDebounce: true);
        if (!context.mounted) return;
        final mainTabsViewModel = context.read<MainTabsViewModel>();
        Navigator.of(context).popUntil((route) => route.isFirst);
        mainTabsViewModel.openRoute('tickets');
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  int _amountHalalas(Destination destination) {
    final amount = destination.priceFrom;
    if (amount == null || amount <= 0) return 0;
    return (amount * 100).round();
  }
}

// ── Add-to-trip pill ───────────────────────────────────────────────────────

class _AddToTripPill extends StatelessWidget {
  const _AddToTripPill({required this.inTrip, required this.onTap});

  final bool inTrip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = inTrip
        ? context.t('map.removeFromTrip')
        : context.t('map.addToTrip');
    final icon = inTrip ? Icons.luggage_rounded : Icons.luggage_outlined;
    final color = AppColors.fuchsia;

    return SizedBox(
      height: 42,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
