import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/network_image_fill.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/features/destination_detail/view/destination_detail_view.dart';
import 'package:visit_app/features/home/viewmodel/home_viewmodel.dart';

/// Full-screen search pushed from the search icon.
class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();
    final copy = homeViewModel.copy;
    final results = _filter(homeViewModel.destinations, _query);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.primaryText),
          decoration: InputDecoration(
            hintText: 'Search destinations...',
            hintStyle: const TextStyle(color: AppColors.mutedText),
            border: InputBorder.none,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: AppColors.secondaryText,
                      size: 20,
                    ),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: _query.isEmpty
          ? _RecentEmpty(copy: copy)
          : results.isEmpty
          ? const _NoResults()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: results.length,
              separatorBuilder: (_, _) =>
                  const Divider(color: AppColors.border, height: 1),
              itemBuilder: (context, index) {
                final destination = results[index];
                return _SearchResultTile(destination: destination, copy: copy);
              },
            ),
    );
  }

  List<Destination> _filter(List<Destination> all, String query) {
    if (query.trim().isEmpty) return all;
    final q = query.toLowerCase();
    return all.where((d) {
      return d.title.toLowerCase().contains(q) ||
          d.subtitle.toLowerCase().contains(q) ||
          d.summary.toLowerCase().contains(q);
    }).toList();
  }
}

class _RecentEmpty extends StatelessWidget {
  const _RecentEmpty({required this.copy});

  final Map<String, String> copy;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_rounded,
            color: AppColors.mutedText,
            size: 48,
          ),
          const SizedBox(height: 16),
          const Text(
            'Search destinations',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find places, experiences and attractions',
            style: TextStyle(color: AppColors.mutedText, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, color: AppColors.mutedText, size: 48),
          SizedBox(height: 16),
          Text(
            'No results found',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try different keywords',
            style: TextStyle(color: AppColors.mutedText, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.destination, required this.copy});

  final Destination destination;
  final Map<String, String> copy;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 56,
          height: 56,
          child: NetworkImageFill(url: destination.imageUrl),
        ),
      ),
      title: Text(
        destination.title,
        style: const TextStyle(
          color: AppColors.primaryText,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Row(
        children: [
          const Icon(Icons.star_rounded, color: AppColors.gold, size: 13),
          const SizedBox(width: 3),
          Text(
            destination.rating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (destination.price.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              destination.price,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        color: AppColors.mutedText,
        size: 16,
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              DestinationDetailView(destination: destination, copy: copy),
        ),
      ),
    );
  }
}
