import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';

class ActionPillRow extends StatelessWidget {
  const ActionPillRow({
    super.key,
    required this.addFavoriteLabel,
    required this.gettingThereLabel,
    required this.visitWebsiteLabel,
    required this.shareLabel,
    required this.isFavorite,
    required this.onAddFavorite,
    required this.onGettingThere,
    required this.onVisitWebsite,
    required this.onShare,
  });

  final String addFavoriteLabel;
  final String gettingThereLabel;
  final String visitWebsiteLabel;
  final String shareLabel;
  final bool isFavorite;
  final VoidCallback onAddFavorite;
  final VoidCallback onGettingThere;
  final VoidCallback onVisitWebsite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _DetailAction(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border,
        addFavoriteLabel,
        AppColors.fuchsia,
        onAddFavorite,
      ),
      _DetailAction(
        Icons.route_outlined,
        gettingThereLabel,
        AppColors.blue,
        onGettingThere,
      ),
      _DetailAction(
        Icons.public_outlined,
        visitWebsiteLabel,
        AppColors.gold,
        onVisitWebsite,
      ),
      _DetailAction(
        Icons.ios_share_outlined,
        shareLabel,
        AppColors.fuchsia,
        onShare,
      ),
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = actions[index];
          return OutlinedButton.icon(
            onPressed: item.onPressed,
            icon: Icon(item.icon, size: 17),
            label: Text(item.label),
            style: OutlinedButton.styleFrom(
              foregroundColor: item.color,
              side: BorderSide(color: item.color, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailAction {
  const _DetailAction(this.icon, this.label, this.color, this.onPressed);

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;
}
