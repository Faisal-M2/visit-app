import 'package:flutter/material.dart';
import 'package:visit_app/data/models/destination.dart';
import 'package:visit_app/features/home/widgets/hero_card.dart';

class HeroDiscovery extends StatelessWidget {
  const HeroDiscovery({
    super.key,
    required this.destinations,
    required this.onOpenDetails,
  });

  final List<Destination> destinations;
  final ValueChanged<Destination> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 292,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: destinations.length,
        itemBuilder: (context, index) {
          final item = destinations[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index == destinations.length - 1 ? 0 : 16,
            ),
            child: HeroCard(
              destination: item,
              onTap: () => onOpenDetails(item),
            ),
          );
        },
      ),
    );
  }
}
