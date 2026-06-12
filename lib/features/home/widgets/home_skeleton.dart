import 'package:flutter/material.dart';
import 'package:visit_app/core/widgets/shimmer_loading.dart';

/// Shimmer placeholder shown by `HomeView` while home content is loading.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerLoading(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Skeleton(width: double.infinity, height: 250, radius: 28),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                children: [
                  Skeleton(width: double.infinity, height: 112, radius: 24),
                  SizedBox(height: 24),
                  Skeleton(width: double.infinity, height: 166, radius: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
