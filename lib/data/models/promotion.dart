class Promotion {
  const Promotion({
    required this.id,
    required this.slug,
    required this.eyebrow,
    required this.title,
    required this.summary,
    required this.ctaLabel,
    required this.discountPercent,
    required this.accentColor,
    required this.ctaUrl,
  });

  final String id;
  final String slug;
  final String eyebrow;
  final String title;
  final String summary;
  final String ctaLabel;
  final int? discountPercent;
  final String? accentColor;
  final String? ctaUrl;

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id'] as String,
      slug: json['slug'] as String? ?? '',
      eyebrow: json['eyebrow'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      ctaLabel: json['cta_label'] as String? ?? '',
      discountPercent: (json['discount_percent'] as num?)?.toInt(),
      accentColor: json['accent_color'] as String?,
      ctaUrl: json['cta_url'] as String?,
    );
  }
}
