import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' show Share;
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/home/home_event_detail.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/data/services/visit_content_service.dart';
import 'package:visit_app/features/auth/view/auth_screen.dart';
import 'package:visit_app/features/destination_detail/widgets/booking_sticky_bar.dart';
import 'package:visit_app/features/destination_detail/widgets/destination_detail_body.dart';
import 'package:visit_app/features/destination_detail/widgets/destination_detail_header.dart';
import 'package:visit_app/features/destination_detail/widgets/destination_getting_there_sheet.dart';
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
    this.event,
  });

  final Destination destination;
  final Map<String, String> copy;

  /// When this screen is showing an event (not a real destination), this carries
  /// the event's booking mode + ids so the action button books a real event
  /// ticket, opens an external link, or shows location — instead of the
  /// destination booking path. Null for real destinations.
  final HomeEventDetail? event;

  @override
  State<DestinationDetailView> createState() => _DestinationDetailViewState();
}

class _DestinationDetailViewState extends State<DestinationDetailView> {
  bool _isBooking = false;
  bool _soldOut = false;
  bool _capacityLoaded = false;
  bool _capacityLoading = false;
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
    _maybeLoadCapacity();
  }

  // For capacity-limited ticket events, reflect "sold out" on the booking bar.
  void _maybeLoadCapacity() {
    if (_capacityLoaded) return;
    final event = widget.event;
    if (event == null ||
        event.bookingMode != 'ticket' ||
        event.capacity == null ||
        event.eventId.isEmpty) {
      return;
    }
    _capacityLoaded = true;
    _capacityLoading = true; // pre-build: button shows a spinner immediately
    context
        .read<TicketWalletViewModel>()
        .eventCapacityStatus(event.eventId)
        .then((status) {
          if (!mounted) return;
          setState(() {
            _capacityLoading = false;
            _soldOut = status?.soldOut ?? false;
          });
        });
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
    final isFav = favViewModel.isFavoriteDestination(widget.destination.id);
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
            onPressed: () => favViewModel.toggleDestination(widget.destination),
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
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              DestinationDetailHeader(destination: widget.destination),
              SliverToBoxAdapter(
                // Decorative band between the image header and the details.
                child: Image.asset(
                  'assets/images/patterns/undertheimage.png',
                  fit: BoxFit.fitWidth,
                  width: double.infinity,
                ),
              ),
              // Breathing room between the band and the details content.
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              DestinationDetailBody(
                destinationId: widget.destination.id,
                description: widget.destination.description,
                gettingThereLabel: text('action.gettingThere').isNotEmpty
                    ? text('action.gettingThere')
                    : context.t('action.gettingThere'),
                visitWebsiteLabel: text('action.visitWebsite').isNotEmpty
                    ? text('action.visitWebsite')
                    : context.t('action.visitWebsite'),
                onGettingThere: () => _showGettingThereSheet(context),
                onVisitWebsite: () => _launchWebsite(context),
                inTrip: inTrip,
                onToggleTrip: () => _toggleTrip(context, tripViewModel, inTrip),
                infoItems: _infoItems,
                onInfoAction: _openInfoAction,
              ),
            ],
          ),
          // Announcement-only events ('info') have no action — hide the bar.
          if (widget.event?.bookingMode != 'info')
            BookingStickyBar(
              price: _displayPrice(context),
              fromLabel: text('detail.from').isNotEmpty
                  ? text('detail.from')
                  : context.t('detail.from'),
              bookNowLabel: text('detail.bookNow').isNotEmpty
                  ? text('detail.bookNow')
                  : context.t('detail.bookNow'),
              isBooking: _isBooking,
              loading: _capacityLoading,
              soldOut: _soldOut,
              soldOutLabel: text('detail.soldOut').isNotEmpty
                  ? text('detail.soldOut')
                  : context.t('detail.soldOut'),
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
      builder: (_) => DestinationGettingThereSheet(
        destinationTitle: destination.title,
        onLaunchMaps: (app) => _launchMaps(app, destination.title),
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
    var url = widget.destination.websiteUrl?.trim();
    if (url == null || url.isEmpty) {
      final errorKey = widget.event != null
          ? 'errors.noWebsiteEvent'
          : 'errors.noWebsiteDestination';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t(errorKey))));
      return;
    }

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final uri = Uri.tryParse(url);
    final messenger = ScaffoldMessenger.of(context);
    final openWebsiteError = context.t('errors.openWebsite');

    if (uri == null) {
      messenger.showSnackBar(SnackBar(content: Text(openWebsiteError)));
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        messenger.showSnackBar(SnackBar(content: Text(openWebsiteError)));
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(openWebsiteError)));
      }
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

  Future<void> _bookTicket(BuildContext context) async {
    final event = widget.event;

    // Non-ticket event actions need no auth — open a link or show location.
    if (event != null && event.bookingMode != 'ticket') {
      if (event.bookingMode == 'external') {
        final url = event.externalUrl?.trim() ?? '';
        if (url.isNotEmpty) {
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        }
      } else if (event.bookingMode == 'location') {
        final query = (event.address?.trim().isNotEmpty ?? false)
            ? event.address!.trim()
            : (event.latitude != null && event.longitude != null)
            ? '${event.latitude},${event.longitude}'
            : event.subtitle;
        _launchGoogleMapsQuery(query);
      }
      return;
    }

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
        final created = (event != null && event.eventId.isNotEmpty)
            ? await ticketViewModel.createTicketForEvent(
                event.eventId,
                title: widget.destination.title,
                imageUrl: widget.destination.imageUrl,
              )
            : await ticketViewModel.createTicketForDestination(
                widget.destination.id,
                title: widget.destination.title,
                imageUrl: widget.destination.imageUrl,
              );
        if (created && context.mounted) {
          final mainTabsViewModel = context.read<MainTabsViewModel>();
          Navigator.of(context).popUntil((route) => route.isFirst);
          mainTabsViewModel.openRoute('tickets');
        } else if (!created &&
            context.mounted &&
            ticketViewModel.lastBookingSoldOut) {
          // Capacity hit between page load and tap — reflect it and explain.
          setState(() => _soldOut = true);
          messenger.showSnackBar(
            SnackBar(content: Text(context.t('detail.eventSoldOut'))),
          );
        } else if (!created &&
            context.mounted &&
            ticketViewModel.requiresReauth) {
          // Session died while idle — prompt a clean re-sign-in instead of a
          // bare failure, then let the user retry the (free) booking.
          messenger.showSnackBar(
            SnackBar(content: Text(context.t('errors.sessionExpired'))),
          );
          await AuthScreen.push(context, isRequired: true);
        }
      } finally {
        if (mounted) setState(() => _isBooking = false);
      }
      return;
    }

    // Paid ticket events book against the event; real destinations unchanged.
    final paidEventId = (event != null && event.eventId.isNotEmpty)
        ? event.eventId
        : null;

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
              eventId: paidEventId,
              metadata: paidEventId != null
                  ? {
                      'event_id': paidEventId,
                      'event_title': widget.destination.title,
                      'product_type': 'ticket',
                    }
                  : {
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

  /// Price shown on the booking bar. Mirrors the booking logic: anything with
  /// no positive [priceFrom] books as a free ticket, so it reads "Free" rather
  /// than a placeholder label like "Ticketed".
  String _displayPrice(BuildContext context) {
    final destination = widget.destination;
    final amount = destination.priceFrom;
    if (amount == null || amount <= 0) return context.t('common.free');
    final label = destination.price.trim();
    if (label.isNotEmpty) return label;
    final formatted = amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '${destination.currencyCode} $formatted';
  }
}
