import 'package:flutter/material.dart';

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
}

class HomeTextLabels {
  const HomeTextLabels({
    required this.discoverMoreTitle,
    required this.categoriesTitle,
    required this.whatsNewTitle,
    required this.eventsForYouTitle,
    required this.exploreOffersTitle,
    required this.exploreAttractionsTitle,
    required this.findExperienceTitle,
    required this.visitStoreTitle,
    required this.whatsOnTitle,
    required this.viewAllLabel,
    required this.followLabel,
    required this.socialTitle,
    required this.socialHeadline,
    required this.socialSubtitle,
    required this.preparedActionMessage,
  });

  final String discoverMoreTitle;
  final String categoriesTitle;
  final String whatsNewTitle;
  final String eventsForYouTitle;
  final String exploreOffersTitle;
  final String exploreAttractionsTitle;
  final String findExperienceTitle;
  final String visitStoreTitle;
  final String whatsOnTitle;
  final String viewAllLabel;
  final String followLabel;
  final String socialTitle;
  final String socialHeadline;
  final String socialSubtitle;
  final String preparedActionMessage;
}

class HomeFeatureCard {
  const HomeFeatureCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.description,
    required this.dateLabel,
    required this.tags,
    required this.priceLabel,
    required this.priceFrom,
    required this.currencyCode,
    required this.bookingDestinationSlug,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String description;
  final String dateLabel;
  final List<String> tags;
  final String priceLabel;
  final double priceFrom;
  final String currencyCode;
  final String bookingDestinationSlug;
}

class HomeQuickAccessItem {
  const HomeQuickAccessItem({
    required this.id,
    required this.label,
    required this.imageUrl,
    required this.relatedTitle,
    required this.relatedSummary,
    required this.relatedEvents,
  });

  final String id;
  final String label;
  final String imageUrl;
  final String relatedTitle;
  final String relatedSummary;
  final List<HomeEventCard> relatedEvents;
}

class HomeSignInCta {
  const HomeSignInCta({
    required this.greeting,
    required this.title,
    required this.summary,
    required this.buttonLabel,
  });

  final String greeting;
  final String title;
  final String summary;
  final String buttonLabel;
}

class HomePromoBanner {
  const HomePromoBanner({
    required this.eyebrow,
    required this.title,
    required this.summary,
    required this.buttonLabel,
    required this.imageUrl,
  });

  final String eyebrow;
  final String title;
  final String summary;
  final String buttonLabel;
  final String imageUrl;
}

class HomeNavigationCard {
  const HomeNavigationCard({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.icon,
  });

  final String id;
  final String title;
  final String imageUrl;
  final IconData icon;
}

class HomeCategoryButton {
  const HomeCategoryButton({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

class HomeEventCard {
  const HomeEventCard({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.tags,
    required this.description,
    required this.imageUrl,
    required this.subtitle,
    required this.priceLabel,
    required this.priceFrom,
    required this.currencyCode,
    required this.bookingDestinationSlug,
  });

  final String id;
  final String title;
  final String dateLabel;
  final List<String> tags;
  final String description;
  final String imageUrl;
  final String subtitle;
  final String priceLabel;
  final double priceFrom;
  final String currencyCode;
  final String bookingDestinationSlug;
}

class HomeEventDetail {
  const HomeEventDetail({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.dateLabel,
    required this.tags,
    required this.imageUrl,
    required this.priceLabel,
    required this.priceFrom,
    required this.currencyCode,
    required this.bookingDestinationSlug,
  });

  factory HomeEventDetail.fromFeature(HomeFeatureCard item) {
    return HomeEventDetail(
      id: item.id,
      title: item.title,
      subtitle: item.subtitle,
      description: item.description,
      dateLabel: item.dateLabel,
      tags: item.tags,
      imageUrl: item.imageUrl,
      priceLabel: item.priceLabel,
      priceFrom: item.priceFrom,
      currencyCode: item.currencyCode,
      bookingDestinationSlug: item.bookingDestinationSlug,
    );
  }

  factory HomeEventDetail.fromEvent(HomeEventCard item) {
    return HomeEventDetail(
      id: item.id,
      title: item.title,
      subtitle: item.subtitle,
      description: item.description,
      dateLabel: item.dateLabel,
      tags: item.tags,
      imageUrl: item.imageUrl,
      priceLabel: item.priceLabel,
      priceFrom: item.priceFrom,
      currencyCode: item.currencyCode,
      bookingDestinationSlug: item.bookingDestinationSlug,
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String dateLabel;
  final List<String> tags;
  final String imageUrl;
  final String priceLabel;
  final double priceFrom;
  final String currencyCode;
  final String bookingDestinationSlug;
}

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

class HomeExperienceCard {
  const HomeExperienceCard({
    required this.id,
    required this.title,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String imageUrl;
}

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

class HomeUtilityLink {
  const HomeUtilityLink({
    required this.id,
    required this.title,
    required this.icon,
  });

  final String id;
  final String title;
  final IconData icon;
}

class HomeWhatsOnCard {
  const HomeWhatsOnCard({
    required this.id,
    required this.title,
    required this.description,
    required this.linkLabel,
  });

  final String id;
  final String title;
  final String description;
  final String linkLabel;
}

class HomeSocialLink {
  const HomeSocialLink({
    required this.id,
    required this.platform,
    required this.handle,
    required this.followers,
    required this.icon,
  });

  final String id;
  final String platform;
  final String handle;
  final String followers;
  final IconData icon;
}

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
