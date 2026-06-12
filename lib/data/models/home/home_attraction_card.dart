/// An attraction tile in the "Explore attractions" Home list.
class HomeAttractionCard {
  const HomeAttractionCard({
    required this.id,
    required this.title,
    required this.category,
    required this.badge,
    required this.description,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String category;
  final String badge;
  final String description;
  final String imageUrl;
}
