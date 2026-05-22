class DiscoverItem {
  const DiscoverItem({
    required this.id,
    required this.slug,
    required this.title,
    required this.imageUrl,
  });

  final String id;
  final String slug;
  final String title;
  final String imageUrl;

  factory DiscoverItem.fromJson(Map<String, dynamic> json) {
    return DiscoverItem(
      id: json['id'] as String,
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
    );
  }
}
