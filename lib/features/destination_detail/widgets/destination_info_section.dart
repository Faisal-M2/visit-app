import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/destination.dart';

class DestinationInfoSection extends StatelessWidget {
  const DestinationInfoSection({
    super.key,
    required this.items,
    required this.onAction,
  });

  final List<DestinationInfoItem> items;
  final void Function(DestinationInfoItem item) onAction;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          _InfoCard(item: items[i], onAction: onAction),
          if (i != items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.item, required this.onAction});

  final DestinationInfoItem item;
  final void Function(DestinationInfoItem item) onAction;

  @override
  Widget build(BuildContext context) {
    final icon = _iconFor(item.iconKey);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.fuchsia.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.fuchsia, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  item.label,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.value,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (item.hasAction) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => onAction(item),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.actionLabel!.trim(),
                          style: const TextStyle(
                            color: AppColors.blue,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.blue,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.open_in_new_rounded,
                          color: AppColors.blue,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String key) {
    return switch (key) {
      'payments' => Icons.payments_outlined,
      'calendar' => Icons.calendar_month_outlined,
      'ticket' => Icons.confirmation_number_outlined,
      'guide' => Icons.emoji_people_outlined,
      'duration' => Icons.hourglass_bottom_outlined,
      'arrival' => Icons.alarm_outlined,
      'age' => Icons.child_care_outlined,
      'parking' => Icons.local_parking_outlined,
      _ => Icons.info_outline_rounded,
    };
  }
}
