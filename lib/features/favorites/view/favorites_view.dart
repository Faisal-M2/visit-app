import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/data/models/home_content.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({super.key});

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  @override
  void initState() {
    super.initState();
    // Refresh whenever the page is opened so it reflects the latest favorites
    // (it's opened from the top app bar rather than kept alive as a tab).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FavoritesViewModel>().refresh();
    });
  }

  void _openEvent(BuildContext context, HomeEventCard event) {
    final homeViewModel = context.read<HomeViewModel>();
    final detail = homeViewModel.detailDestinationFor(
      HomeEventDetail.fromEvent(event),
    );
    if (detail == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            DestinationDetailView(destination: detail, copy: homeViewModel.copy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FavoritesViewModel>();
    final homeCopy = context.watch<HomeViewModel>().copy;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Text(
              context.t('favorites.title'),
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (viewModel.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyFavorites(),
          )
        else ...[
          if (viewModel.favoriteEvents.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              sliver: SliverList.separated(
                itemCount: viewModel.favoriteEvents.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final event = viewModel.favoriteEvents[index];
                  return _FavoriteEventCard(
                    event: event,
                    onTap: () => _openEvent(context, event),
                    onRemove: () => viewModel.toggleEvent(event.id),
                  );
                },
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            sliver: SliverList.separated(
              itemCount: viewModel.favoriteDestinations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final destination = viewModel.favoriteDestinations[index];
                return _FavoriteCard(
                  destination: destination,
                  copy: homeCopy,
                  onRemove: () => viewModel.toggleDestination(destination),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.fuchsia,
              size: 48,
            ),
            const SizedBox(height: 18),
            Text(
              context.t('favorites.emptyTitle'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              context.t('favorites.emptyBody'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.destination,
    required this.copy,
    required this.onRemove,
  });

  final Destination destination;
  final Map<String, String> copy;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              DestinationDetailView(destination: destination, copy: copy),
        ),
      ),
      child: _FavoriteRow(
        heroTag: 'fav_${destination.id}',
        imageUrl: destination.imageUrl,
        title: destination.title,
        onRemove: onRemove,
        trailing: Row(
          children: [
            const Icon(Icons.star_rounded, color: AppColors.gold, size: 14),
            const SizedBox(width: 3),
            Text(
              destination.rating.toStringAsFixed(1),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              destination.price.isNotEmpty
                  ? destination.price
                  : context.t('common.free'),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteEventCard extends StatelessWidget {
  const _FavoriteEventCard({
    required this.event,
    required this.onTap,
    required this.onRemove,
  });

  final HomeEventCard event;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final subtitle = event.dateLabel.isNotEmpty
        ? event.dateLabel
        : event.subtitle;
    return GestureDetector(
      onTap: onTap,
      child: _FavoriteRow(
        heroTag: 'fav_event_${event.id}',
        imageUrl: event.imageUrl,
        title: event.title,
        onRemove: onRemove,
        trailing: Row(
          children: [
            if (subtitle.isNotEmpty)
              Flexible(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ),
            if (event.priceLabel.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                event.priceLabel,
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shared row layout for a favourite card (image + title + trailing + remove).
class _FavoriteRow extends StatelessWidget {
  const _FavoriteRow({
    required this.heroTag,
    required this.imageUrl,
    required this.title,
    required this.trailing,
    required this.onRemove,
  });

  final String heroTag;
  final String imageUrl;
  final String title;
  final Widget trailing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadiusDirectional.horizontal(
              start: Radius.circular(20),
            ),
            child: SizedBox(
              width: 120,
              child: Hero(tag: heroTag, child: NetworkImageFill(url: imageUrl)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  trailing,
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.favorite_rounded, color: AppColors.fuchsia),
          ),
        ],
      ),
    );
  }
}
