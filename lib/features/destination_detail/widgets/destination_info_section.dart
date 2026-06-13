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

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _InfoRow(item: items[i], onAction: onAction),
            if (i != items.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: AppColors.border.withValues(alpha: 0.5),
                indent: 18,
                endIndent: 18,
              ),
          ],
        ],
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
    final icon = _iconFor(item.iconKey);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.fuchsia, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 100,
                  child: Text(
                    item.label,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.value,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      if (item.hasAction) ...[
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => onAction(item),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.actionLabel!.trim(),
                                style: const TextStyle(
                                  color: AppColors.blue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.blue,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.open_in_new_rounded,
                                color: AppColors.blue,
                                size: 13,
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
      'time' => Icons.access_time_outlined,
      'location' => Icons.location_on_outlined,
      'arrival' => Icons.alarm_outlined,
      'age' => Icons.child_care_outlined,
      'parking' => Icons.local_parking_outlined,
      _ => Icons.info_outline_rounded,
    };
  }
}
