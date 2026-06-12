/// Copy for the Home footer (powered-by, add-business CTA, rating prompt,
/// partner logos, copyright).
class HomeFooterContent {
  const HomeFooterContent({
    required this.poweredBy,
    required this.addBusinessTitle,
    required this.addBusinessSubtitle,
    required this.ratingTitle,
    required this.ratingSubtitle,
    required this.ratingOptions,
    required this.partnerLogosLabel,
    required this.copyright,
    required this.appVersion,
    required this.privacyPolicy,
  });

  final String poweredBy;
  final String addBusinessTitle;
  final String addBusinessSubtitle;
  final String ratingTitle;
  final String ratingSubtitle;
  final List<String> ratingOptions;
  final String partnerLogosLabel;
  final String copyright;
  final String appVersion;
  final String privacyPolicy;
}
