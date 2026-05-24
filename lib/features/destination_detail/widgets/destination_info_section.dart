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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
        child: Column(
          children: [
            for (var index = 0; index < items.length; index++) ...[
              _InfoRow(item: items[index], onAction: onAction),
              if (index != items.length - 1)
                Divider(
                  height: 20,
                  color: AppColors.border.withValues(alpha: 0.55),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.item, required this.onAction});

  final DestinationInfoItem item;
  final void Function(DestinationInfoItem item) onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Icon(
              _iconFor(item.iconKey),
              color: AppColors.gold,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.value,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (item.hasAction) ...[
                  const SizedBox(height: 3),
                  TextButton.icon(
                    onPressed: () => onAction(item),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.blue,
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      alignment: Alignment.centerLeft,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.open_in_new_rounded, size: 14),
                    label: Text(item.actionLabel!.trim()),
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
