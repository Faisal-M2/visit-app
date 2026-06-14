import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/features/home/widgets/shared/home_cards.dart';
import 'package:visit_app/features/home/widgets/shared/home_section_layout.dart';

class VisitStoreSection extends StatelessWidget {
  const VisitStoreSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.products,
    required this.paymentLink,
    required this.onViewAll,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final List<HomeProductCard> products;
  final String paymentLink;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      title: title,
      actionLabel: actionLabel,
      onViewAll: onViewAll,
      subtitle: subtitle,
      child: Column(
        children: [
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) =>
                  ProductCard(product: products[index]),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              paymentLink,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
