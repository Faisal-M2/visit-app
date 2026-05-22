import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' show Share;
import 'package:url_launcher/url_launcher.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/app_bar_icon.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/payment_checkout_args.dart';
import 'package:visit_app/features/ai_concierge/view/ai_concierge_view.dart';
import 'package:visit_app/features/ai_concierge/viewmodel/ai_concierge_viewmodel.dart';
import 'package:visit_app/features/destination_detail/widgets/action_pill_row.dart';
import 'package:visit_app/features/destination_detail/widgets/ai_concierge_hint.dart';
import 'package:visit_app/features/destination_detail/widgets/booking_sticky_bar.dart';
import 'package:visit_app/features/destination_detail/widgets/opening_hours_row.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/payments/view/moyasar_checkout_view.dart';
import 'package:visit_app/features/search/view/search_view.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_wallet_viewmodel.dart';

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

  String text(String key) => widget.copy[key] ?? '';

  @override
  Widget build(BuildContext context) {
    final favViewModel = context.watch<FavoritesViewModel>();
    final isFav = favViewModel.isFavorite(widget.destination.id);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        actions: [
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
                      Positioned(
                        left: 20,
                        right: 20,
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
                                  '${widget.destination.rating} premium rated',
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
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 132),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ActionPillRow(
                        addFavoriteLabel: text('action.addFavorite').isNotEmpty
                            ? text('action.addFavorite')
                            : isFav
                            ? 'Saved'
                            : 'Save',
                        gettingThereLabel:
                            text('action.gettingThere').isNotEmpty
                            ? text('action.gettingThere')
                            : 'Getting There',
                        visitWebsiteLabel:
                            text('action.visitWebsite').isNotEmpty
                            ? text('action.visitWebsite')
                            : 'Website',
                        shareLabel: text('action.share').isNotEmpty
                            ? text('action.share')
                            : 'Share',
                        isFavorite: isFav,
                        onAddFavorite: () =>
                            favViewModel.toggle(widget.destination),
                        onGettingThere: () => _showGettingThereSheet(context),
                        onVisitWebsite: () => _launchWebsite(context),
                        onShare: () => _shareDestination(),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        widget.destination.description,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 15,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        text('detail.openingHours').isNotEmpty
                            ? text('detail.openingHours')
                            : 'Opening Hours',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      ...widget.destination.openingHours.map(
                        (hours) => OpeningHoursRow(hours: hours),
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: () => _openAiConcierge(context),
                        child: AiConciergeHint(
                          text: text('detail.aiHint').isNotEmpty
                              ? text('detail.aiHint')
                              : 'Ask our AI Concierge anything about this destination — transport, tips, best times to visit and more.',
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
                : 'Start from',
            bookNowLabel: text('detail.bookNow').isNotEmpty
                ? text('detail.bookNow')
                : 'Book now!',
            isBooking: _isBooking,
            onBookNow: () => _bookTicket(context),
          ),
        ],
      ),
    );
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
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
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
              'Getting to ${destination.title}',
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Located in Al Ula, Saudi Arabia. The easiest way to get there is by '
              'booking a ride via Uber or Careem, or joining a guided tour.',
              style: TextStyle(color: AppColors.secondaryText, height: 1.45),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _launchMaps('uber', destination.title),
                    icon: const Icon(Icons.local_taxi_outlined),
                    label: const Text('Uber'),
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
                    label: const Text('Careem'),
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
                label: const Text('Open in Google Maps'),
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
    final encoded = Uri.encodeComponent(
      '$destinationName, Al Ula, Saudi Arabia',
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
        uri = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$encoded',
        );
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the app.')),
        );
      }
    }
  }

  Future<void> _launchWebsite(BuildContext context) async {
    final url = widget.destination.websiteUrl;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No website available for this destination.'),
        ),
      );
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open website.')),
      );
    }
  }

  Future<void> _shareDestination() async {
    final destination = widget.destination;
    final url = destination.websiteUrl ?? destination.bookingUrl ?? '';
    final message = url.isNotEmpty
        ? '${destination.title} — ${destination.summary}\n$url'
        : '${destination.title} — ${destination.summary}\nVisit Al Ula';
    await Share.share(message);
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
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ticketViewModel.text('ticket.signInRequired').isNotEmpty
                ? ticketViewModel.text('ticket.signInRequired')
                : 'Sign in to book tickets.',
          ),
        ),
      );
      return;
    }

    final amountHalalas = _amountHalalas(widget.destination);
    if (amountHalalas <= 0) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Booking is not available for this destination.'),
        ),
      );
      return;
    }

    setState(() => _isBooking = true);
    try {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MoyasarCheckoutView(
            args: PaymentCheckoutArgs(
              destination: widget.destination,
              amountHalalas: amountHalalas,
              description: 'Visit Al Ula ticket - ${widget.destination.title}',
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
