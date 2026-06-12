/// An offer tile in the "Explore offers" Home list.
class HomeOfferCard {
  const HomeOfferCard({
    required this.id,
    required this.title,
    required this.category,
    required this.priceLabel,
    required this.oldPriceLabel,
    required this.description,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String category;
  final String priceLabel;
  final String oldPriceLabel;
  final String description;
  final String imageUrl;
}
