import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/events/widgets/event_list_card.dart';
import 'package:visit_app/features/events/widgets/events_filter_bar.dart';

/// Full-screen "View All" list of events: a search box and category-type
/// filter (Entertainment, Culture, …) over rich single-column cards. Uses the
/// existing event data only.
class EventsListView extends StatefulWidget {
  const EventsListView({
    super.key,
    required this.title,
    required this.items,
    required this.favoriteIds,
    required this.onItemTap,
    required this.onFavoriteTap,
  });

  final String title;
  final List<HomeEventCard> items;
  final Set<String> favoriteIds;
  final ValueChanged<HomeEventCard> onItemTap;
  final ValueChanged<String> onFavoriteTap;

  @override
  State<EventsListView> createState() => _EventsListViewState();
}

class _EventsListViewState extends State<EventsListView> {
  late final Set<String> _favorites = {...widget.favoriteIds};
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _query = '';
  String? _selectedCategory;

  /// True once the list is scrolled past the search box — the box hides and a
  /// search icon takes its place in the app bar.
  bool _searchCollapsed = false;

  /// Distinct event types (the first tag of each card), in first-seen order.
  late final List<String> _categories = _deriveCategories();

  List<String> _deriveCategories() {
    final seen = <String>{};
    final ordered = <String>[];
    for (final item in widget.items) {
      if (item.tags.isEmpty) continue;
      final category = item.tags.first;
      if (seen.add(category)) ordered.add(category);
    }
    return ordered;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final collapsed =
        _scrollController.hasClients && _scrollController.offset > 8;
    if (collapsed != _searchCollapsed) {
      setState(() => _searchCollapsed = collapsed);
    }
  }

  /// Scroll back to the top, which re-reveals the search box.
  void _revealSearch() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favorites.remove(id)) _favorites.add(id);
    });
    widget.onFavoriteTap(id);
  }

  List<HomeEventCard> get _filteredItems {
    final query = _query.trim().toLowerCase();
    return widget.items
        .where((item) {
          final matchesCategory =
              _selectedCategory == null ||
              (item.tags.isNotEmpty && item.tags.first == _selectedCategory);
          if (!matchesCategory) return false;
          if (query.isEmpty) return true;
          return item.title.toLowerCase().contains(query) ||
              item.subtitle.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(widget.title),
        leading: const BackButton(),
        actions: [
          // Surfaces only once the search box has scrolled away; tapping it
          // scrolls back up to reveal the box again.
          if (_searchCollapsed)
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: _revealSearch,
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          EventsFilterBar(
            searchController: _searchController,
            searchCollapsed: _searchCollapsed,
            categories: _categories,
            selectedCategory: _selectedCategory,
            onQueryChanged: (value) => setState(() => _query = value),
            onCategorySelected: (category) =>
                setState(() => _selectedCategory = category),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      context.t('events.noResults'),
                      style: const TextStyle(color: AppColors.secondaryText),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 18),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return EventListCard(
                        item: item,
                        isFavorite: _favorites.contains(item.id),
                        onTap: () => widget.onItemTap(item),
                        onFavoriteTap: () => _toggleFavorite(item.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
