import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/translation_assets.dart';
import 'package:visit_app/core/utils/price_tags.dart';
import 'package:visit_app/data/models/home/home_content.dart';
import 'package:visit_app/data/services/home_content_repository.dart';

const String _visitImagesBase =
    'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/incoming';

/// [HomeContentRepository] backed by the bundled translation assets — the
/// app's current (mock) source of Home content.
class MockHomeContentRepository implements HomeContentRepository {
  const MockHomeContentRepository();

  @override
  Future<HomeContent> getHomeContent({String locale = 'en'}) async {
    final data = await TranslationAssets.load(locale);
    final content =
        TranslationAssets.valueAt(data, 'homeContent') as Map<String, dynamic>;

    return HomeContent(
      title: _string(content, 'title'),
      summary: _string(content, 'summary'),
      featured: _maps(content, 'featured').map(_featureCard).toList(),
      quickAccessItems: _maps(
        content,
        'quickAccessItems',
      ).map(_quickAccessItem).toList(),
      signInCta: _signInCta(_map(content, 'signInCta')),
      promoBanner: _promoBanner(_map(content, 'promoBanner')),
      discoverCards: _maps(content, 'discoverCards').map(_navCard).toList(),
      categoryItems: _maps(content, 'categoryItems').map(_category).toList(),
      whatsNew: _maps(content, 'whatsNew').map(_eventCard).toList(),
      eventsForYou: _maps(content, 'eventsForYou').map(_eventCard).toList(),
      offers: _maps(content, 'offers').map(_offer).toList(),
      attractions: _maps(content, 'attractions').map(_attraction).toList(),
      experiences: _maps(content, 'experiences').map(_experience).toList(),
      products: _maps(content, 'products').map(_product).toList(),
      storeSubtitle: _string(content, 'storeSubtitle'),
      storePaymentLink: _string(content, 'storePaymentLink'),
      utilityLinks: _maps(content, 'utilityLinks').map(_utilityLink).toList(),
      whatsOn: _maps(content, 'whatsOn').map(_whatsOn).toList(),
      social: _maps(content, 'social').map(_social).toList(),
      footer: _footer(_map(content, 'footer')),
      labels: _labels(_map(content, 'labels')),
    );
  }

  HomeFeatureCard _featureCard(Map<String, dynamic> item) {
    return HomeFeatureCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      subtitle: _string(item, 'subtitle'),
      imageUrl: _image(_string(item, 'imageUrl')),
      description: _string(item, 'description'),
      dateLabel: _string(item, 'dateLabel'),
      tags: tagsForPrice(_strings(item, 'tags'), _double(item, 'priceFrom')),
      priceLabel: _string(item, 'priceLabel'),
      priceFrom: _double(item, 'priceFrom'),
      currencyCode: _string(item, 'currencyCode', fallback: 'SAR'),
      bookingDestinationSlug: _string(item, 'bookingDestinationSlug'),
    );
  }

  HomeQuickAccessItem _quickAccessItem(Map<String, dynamic> item) {
    return HomeQuickAccessItem(
      id: _string(item, 'id'),
      label: _string(item, 'label'),
      imageUrl: _image(_string(item, 'imageUrl')),
      relatedTitle: _string(item, 'relatedTitle'),
      relatedSummary: _string(item, 'relatedSummary'),
      relatedEvents: _maps(item, 'relatedEvents').map(_eventCard).toList(),
    );
  }

  HomeSignInCta _signInCta(Map<String, dynamic> item) {
    return HomeSignInCta(
      greeting: _string(item, 'greeting'),
      title: _string(item, 'title'),
      summary: _string(item, 'summary'),
      buttonLabel: _string(item, 'buttonLabel'),
    );
  }

  HomePromoBanner _promoBanner(Map<String, dynamic> item) {
    return HomePromoBanner(
      eyebrow: _string(item, 'eyebrow'),
      title: _string(item, 'title'),
      summary: _string(item, 'summary'),
      buttonLabel: _string(item, 'buttonLabel'),
      imageUrl: _image(_string(item, 'imageUrl')),
    );
  }

  HomeNavigationCard _navCard(Map<String, dynamic> item) {
    return HomeNavigationCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      icon: _icon(_string(item, 'icon')),
      imageUrl: _image(_string(item, 'imageUrl')),
    );
  }

  HomeCategoryButton _category(Map<String, dynamic> item) {
    return HomeCategoryButton(
      id: _string(item, 'id'),
      label: _string(item, 'label'),
      icon: _icon(_string(item, 'icon')),
      color: _color(_string(item, 'color')),
    );
  }

  HomeEventCard _eventCard(Map<String, dynamic> item) {
    return HomeEventCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      dateLabel: _string(item, 'dateLabel'),
      tags: tagsForPrice(_strings(item, 'tags'), _double(item, 'priceFrom')),
      description: _string(item, 'description'),
      imageUrl: _image(_string(item, 'imageUrl')),
      subtitle: _string(item, 'subtitle'),
      priceLabel: _string(item, 'priceLabel'),
      priceFrom: _double(item, 'priceFrom'),
      currencyCode: _string(item, 'currencyCode', fallback: 'SAR'),
      bookingDestinationSlug: _string(item, 'bookingDestinationSlug'),
      durationLabel: item['durationLabel'] as String?,
      arrivalTime: item['arrivalTime'] as String?,
      ageRestriction: item['ageRestriction'] as String?,
      parking: item['parking'] as String?,
      externalUrl: item['externalUrl'] as String?,
      logoUrl: item['logoUrl'] is String
          ? _image(item['logoUrl'] as String)
          : null,
    );
  }

  HomeOfferCard _offer(Map<String, dynamic> item) {
    return HomeOfferCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      category: _string(item, 'category'),
      priceLabel: _string(item, 'priceLabel'),
      oldPriceLabel: _string(item, 'oldPriceLabel'),
      description: _string(item, 'description'),
      imageUrl: _image(_string(item, 'imageUrl')),
    );
  }

  HomeAttractionCard _attraction(Map<String, dynamic> item) {
    return HomeAttractionCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      category: _string(item, 'category'),
      badge: _string(item, 'badge'),
      description: _string(item, 'description'),
      imageUrl: _image(_string(item, 'imageUrl')),
    );
  }

  HomeExperienceCard _experience(Map<String, dynamic> item) {
    return HomeExperienceCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      imageUrl: _image(_string(item, 'imageUrl')),
    );
  }

  HomeProductCard _product(Map<String, dynamic> item) {
    return HomeProductCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      priceLabel: _string(item, 'priceLabel'),
      imageUrl: _image(_string(item, 'imageUrl')),
    );
  }

  HomeUtilityLink _utilityLink(Map<String, dynamic> item) {
    return HomeUtilityLink(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      icon: _icon(_string(item, 'icon')),
    );
  }

  HomeWhatsOnCard _whatsOn(Map<String, dynamic> item) {
    return HomeWhatsOnCard(
      id: _string(item, 'id'),
      title: _string(item, 'title'),
      description: _string(item, 'description'),
      linkLabel: _string(item, 'linkLabel'),
    );
  }

  HomeSocialLink _social(Map<String, dynamic> item) {
    return HomeSocialLink(
      id: _string(item, 'id'),
      platform: _string(item, 'platform'),
      handle: _string(item, 'handle'),
      url: _string(item, 'url'),
      icon: _icon(_string(item, 'icon')),
      followers: _string(item, 'followers'),
    );
  }

  HomeFooterContent _footer(Map<String, dynamic> item) {
    return HomeFooterContent(
      poweredBy: _string(item, 'poweredBy'),
      addBusinessTitle: _string(item, 'addBusinessTitle'),
      addBusinessSubtitle: _string(item, 'addBusinessSubtitle'),
      ratingTitle: _string(item, 'ratingTitle'),
      ratingSubtitle: _string(item, 'ratingSubtitle'),
      ratingOptions: _strings(item, 'ratingOptions'),
      partnerLogosLabel: _string(item, 'partnerLogosLabel'),
      copyright: _string(item, 'copyright'),
      appVersion: _string(item, 'appVersion'),
      privacyPolicy: _string(item, 'privacyPolicy'),
    );
  }

  HomeTextLabels _labels(Map<String, dynamic> item) {
    return HomeTextLabels(
      discoverMoreTitle: _string(item, 'discoverMoreTitle'),
      categoriesTitle: _string(item, 'categoriesTitle'),
      whatsNewTitle: _string(item, 'whatsNewTitle'),
      eventsForYouTitle: _string(item, 'eventsForYouTitle'),
      exploreOffersTitle: _string(item, 'exploreOffersTitle'),
      exploreAttractionsTitle: _string(item, 'exploreAttractionsTitle'),
      findExperienceTitle: _string(item, 'findExperienceTitle'),
      visitStoreTitle: _string(item, 'visitStoreTitle'),
      whatsOnTitle: _string(item, 'whatsOnTitle'),
      viewAllLabel: _string(item, 'viewAllLabel'),
      followLabel: _string(item, 'followLabel'),
      socialTitle: _string(item, 'socialTitle'),
      socialHeadline: _string(item, 'socialHeadline'),
      socialSubtitle: _string(item, 'socialSubtitle'),
      preparedActionMessage: _string(item, 'preparedActionMessage'),
    );
  }

  static Map<String, dynamic> _map(Map<String, dynamic> data, String key) {
    return Map<String, dynamic>.from(data[key] as Map? ?? const {});
  }

  static List<Map<String, dynamic>> _maps(
    Map<String, dynamic> data,
    String key,
  ) {
    return (data[key] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static List<String> _strings(Map<String, dynamic> data, String key) {
    return (data[key] as List? ?? const [])
        .map((value) => value.toString())
        .toList();
  }

  static String _string(
    Map<String, dynamic> data,
    String key, {
    String fallback = '',
  }) {
    final value = data[key];
    return value is String ? value : fallback;
  }

  static double _double(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is num) return value.toDouble();
    return 0;
  }

  static String _image(String value) {
    if (value.startsWith('visit:')) {
      return '$_visitImagesBase/${value.substring(6)}';
    }
    return value;
  }

  static IconData _icon(String key) {
    return switch (key) {
      'ticket' => Icons.confirmation_number_outlined,
      'explore' => Icons.explore_outlined,
      'offer' => Icons.local_offer_outlined,
      'route' => Icons.route_outlined,
      'today' => Icons.today_outlined,
      'date' => Icons.date_range_outlined,
      'sun' => Icons.wb_sunny_outlined,
      'theater' => Icons.theater_comedy_outlined,
      'sparkle' => Icons.auto_awesome_outlined,
      'business' => Icons.business_center_outlined,
      'music' => Icons.music_note_outlined,
      'terrain' => Icons.terrain_outlined,
      'sports' => Icons.sports_soccer_outlined,
      'spa' => Icons.spa_outlined,
      'hotel' => Icons.hotel_outlined,
      'food' => Icons.restaurant_outlined,
      'heritage' => Icons.account_balance_outlined,
      'shopping' => Icons.shopping_bag_outlined,
      'art' => Icons.palette_outlined,
      'feedback' => Icons.feedback_outlined,
      'book' => Icons.menu_book_outlined,
      'support' => Icons.support_agent_outlined,
      'camera' => Icons.camera_alt_outlined,
      'email' => Icons.alternate_email_outlined,
      'video' => Icons.music_video_outlined,
      'chat' => Icons.chat_bubble_outline_rounded,
      _ => Icons.widgets_outlined,
    };
  }

  static Color _color(String key) {
    return switch (key) {
      'blue' => AppColors.categoryBlue,
      'pink' => AppColors.categoryPink,
      'green' => AppColors.categoryGreen,
      'orange' => AppColors.categoryOrange,
      'purple' => AppColors.categoryPurple,
      'cyan' => AppColors.categoryCyan,
      'gold' => AppColors.gold,
      'coral' => AppColors.categoryCoral,
      'yellow' => AppColors.categoryYellow,
      'fuchsia' => AppColors.fuchsia,
      _ => AppColors.fuchsia,
    };
  }
}
