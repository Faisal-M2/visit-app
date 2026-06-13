import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/widgets/section_title.dart';

class HorizontalSection extends StatelessWidget {
  const HorizontalSection({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onViewAll,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onViewAll;
  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 0, 0),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: SectionTitle(
              title: title,
              action: actionLabel,
              onAction: onViewAll,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: itemCount,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: itemBuilder,
            ),
          ),
        ],
      ),
    );
  }
}

/// Desktop grid layout for card sections — replaces horizontal scroll with a grid.
class DesktopGridSection extends StatelessWidget {
  const DesktopGridSection({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onViewAll,
    required this.itemCount,
    required this.itemBuilder,
    this.crossAxisCount = 3,
    this.mainAxisExtent = 360,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onViewAll;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final int crossAxisCount;
  final double mainAxisExtent;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        children: [
          SectionTitle(title: title, action: actionLabel, onAction: onViewAll),
          const SizedBox(height: 16),
          GridView.builder(
            itemCount: itemCount,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: mainAxisExtent,
            ),
            itemBuilder: itemBuilder,
          ),
        ],
      ),
    );
  }
}

class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.title,
    required this.child,
    this.actionLabel,
    this.onViewAll,
    this.subtitle,
  });

  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onViewAll;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: title, action: actionLabel, onAction: onViewAll),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}
