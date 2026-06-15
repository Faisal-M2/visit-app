import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/empty_state.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/favorites/viewmodel/favorites_viewmodel.dart';
import 'package:visit_app/features/favorites/widgets/favorite_cards.dart';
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
    // Refresh whenever the page is  opened so it reflects the latest favorites
    // ((it's opened from the top app bar rather than kept alive as a tab)).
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
        builder: (_) => DestinationDetailView(
          destination: detail,
          copy: homeViewModel.copy,
        ),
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
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.favorite_border_rounded,
              iconColor: AppColors.fuchsia,
              iconGap: 18,
              padding: const EdgeInsets.all(34),
              title: context.t('favorites.emptyTitle'),
              titleStyle: Theme.of(context).textTheme.headlineMedium,
              subtitle: context.t('favorites.emptyBody'),
            ),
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
                  return FavoriteEventCard(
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
                return FavoriteCard(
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
