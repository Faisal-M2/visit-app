import 'package:visit_app/data/models/home/home_attraction_card.dart';
import 'package:visit_app/data/models/home/home_category_button.dart';
import 'package:visit_app/data/models/home/home_event_card.dart';
import 'package:visit_app/data/models/home/home_experience_card.dart';
import 'package:visit_app/data/models/home/home_feature_card.dart';
import 'package:visit_app/data/models/home/home_footer_content.dart';
import 'package:visit_app/data/models/home/home_navigation_card.dart';
import 'package:visit_app/data/models/home/home_offer_card.dart';
import 'package:visit_app/data/models/home/home_product_card.dart';
import 'package:visit_app/data/models/home/home_promo_banner.dart';
import 'package:visit_app/data/models/home/home_quick_access_item.dart';
import 'package:visit_app/data/models/home/home_sign_in_cta.dart';
import 'package:visit_app/data/models/home/home_social_link.dart';
import 'package:visit_app/data/models/home/home_text_labels.dart';
import 'package:visit_app/data/models/home/home_utility_link.dart';
import 'package:visit_app/data/models/home/home_whats_on_card.dart';

// Feature barrel: importing this file gives access to every Home model, so
// consumers don't need to know the per-class file layout.
export 'package:visit_app/data/models/home/home_attraction_card.dart';
export 'package:visit_app/data/models/home/home_category_button.dart';
export 'package:visit_app/data/models/home/home_event_card.dart';
export 'package:visit_app/data/models/home/home_event_detail.dart';
export 'package:visit_app/data/models/home/home_experience_card.dart';
export 'package:visit_app/data/models/home/home_feature_card.dart';
export 'package:visit_app/data/models/home/home_footer_content.dart';
export 'package:visit_app/data/models/home/home_navigation_card.dart';
export 'package:visit_app/data/models/home/home_offer_card.dart';
export 'package:visit_app/data/models/home/home_product_card.dart';
export 'package:visit_app/data/models/home/home_promo_banner.dart';
export 'package:visit_app/data/models/home/home_quick_access_item.dart';
export 'package:visit_app/data/models/home/home_sign_in_cta.dart';
export 'package:visit_app/data/models/home/home_social_link.dart';
export 'package:visit_app/data/models/home/home_text_labels.dart';
export 'package:visit_app/data/models/home/home_utility_link.dart';
export 'package:visit_app/data/models/home/home_whats_on_card.dart';

/// Aggregate root for everything the Home page renders, as loaded by
/// `HomeContentRepository`.
class HomeContent {
  const HomeContent({
    required this.title,
    required this.summary,
    required this.featured,
    required this.quickAccessItems,
    required this.signInCta,
    required this.promoBanner,
    required this.discoverCards,
    required this.categoryItems,
    required this.whatsNew,
    required this.eventsForYou,
    required this.offers,
    required this.attractions,
    required this.experiences,
    required this.products,
    required this.storeSubtitle,
    required this.storePaymentLink,
    required this.utilityLinks,
    required this.whatsOn,
    required this.social,
    required this.footer,
    required this.labels,
  });

  final String title;
  final String summary;
  final List<HomeFeatureCard> featured;
  final List<HomeQuickAccessItem> quickAccessItems;
  final HomeSignInCta signInCta;
  final HomePromoBanner promoBanner;
  final List<HomeNavigationCard> discoverCards;
  final List<HomeCategoryButton> categoryItems;
  final List<HomeEventCard> whatsNew;
  final List<HomeEventCard> eventsForYou;
  final List<HomeOfferCard> offers;
  final List<HomeAttractionCard> attractions;
  final List<HomeExperienceCard> experiences;
  final List<HomeProductCard> products;
  final String storeSubtitle;
  final String storePaymentLink;
  final List<HomeUtilityLink> utilityLinks;
  final List<HomeWhatsOnCard> whatsOn;
  final List<HomeSocialLink> social;
  final HomeFooterContent footer;
  final HomeTextLabels labels;

  /// Returns a copy with the event lists replaced — used to overlay
  /// Supabase-backed events on top of the JSON-sourced base content.
  HomeContent copyWith({
    List<HomeEventCard>? whatsNew,
    List<HomeEventCard>? eventsForYou,
  }) {
    return HomeContent(
      title: title,
      summary: summary,
      featured: featured,
      quickAccessItems: quickAccessItems,
      signInCta: signInCta,
      promoBanner: promoBanner,
      discoverCards: discoverCards,
      categoryItems: categoryItems,
      whatsNew: whatsNew ?? this.whatsNew,
      eventsForYou: eventsForYou ?? this.eventsForYou,
      offers: offers,
      attractions: attractions,
      experiences: experiences,
      products: products,
      storeSubtitle: storeSubtitle,
      storePaymentLink: storePaymentLink,
      utilityLinks: utilityLinks,
      whatsOn: whatsOn,
      social: social,
      footer: footer,
      labels: labels,
    );
  }
}
