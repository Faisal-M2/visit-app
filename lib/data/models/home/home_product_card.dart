/// A product tile in the "Visit store" Home section.
class HomeProductCard {
  const HomeProductCard({
    required this.id,
    required this.title,
    required this.priceLabel,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String priceLabel;
  final String imageUrl;
}
