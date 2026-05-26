import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/data/models/home_content.dart';

const String _visitImagesBase =
    'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/incoming';

abstract class HomeContentRepository {
  Future<HomeContent> getHomeContent({String locale = 'en'});
}

class MockHomeContentRepository implements HomeContentRepository {
  const MockHomeContentRepository();

  @override
  Future<HomeContent> getHomeContent({String locale = 'en'}) async {
    return HomeContent(
      title: 'Visit Sharqia',
      summary:
          'Discover events, attractions, offers, experiences, and services across the Eastern Province.',
      featured: const [
        HomeFeatureCard(
          id: 'saudi-film-festival-12',
          title: 'Saudi Film Festival 12',
          subtitle: 'Framing the Future of Saudi Cinema',
          description:
              'A flagship cinema gathering in Sharqia with screenings, talks, workshops, and industry sessions celebrating Saudi film talent.',
          dateLabel: '28 May to 31 May',
          tags: ['Cinema', 'Festival'],
          priceLabel: 'From SAR 120',
          priceFrom: 120,
          currencyCode: 'SAR',
          bookingDestinationSlug: 'khobar-corniche',
          imageUrl: '$_visitImagesBase/image-01.jpeg',
        ),
        HomeFeatureCard(
          id: 'ithra-short-play-contest',
          title: 'Ithra Short Play Contest',
          subtitle: 'Where talent meets the spotlight.',
          description:
              'Watch emerging theatre performers compete on stage through short, energetic productions hosted at Ithra.',
          dateLabel: '29 May to 29 May',
          tags: ['Theatre', 'Festival'],
          priceLabel: 'From SAR 95',
          priceFrom: 95,
          currencyCode: 'SAR',
          bookingDestinationSlug: 'khobar-corniche',
          imageUrl: '$_visitImagesBase/image-07.jpeg',
        ),
      ],
      quickAccessItems: const [
        HomeQuickAccessItem(
          id: 'khobar-season',
          label: 'Khobar Season',
          imageUrl: '$_visitImagesBase/image-23.jpeg',
          relatedTitle: 'Khobar Season picks',
          relatedSummary: 'Waterfront shows, film nights, and family outings.',
          relatedEvents: [
            HomeEventCard(
              id: 'khobar-season-waterfront',
              title: 'Khobar Waterfront Nights',
              dateLabel: '28 May to 31 May',
              tags: ['Season', 'Entertainment'],
              subtitle: 'Live nights by the corniche',
              description:
                  'Outdoor performances, food pop-ups, and family activities across Khobar waterfront.',
              priceLabel: 'Free entry',
              priceFrom: 0,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'khobar-corniche',
              imageUrl: '$_visitImagesBase/image-23.jpeg',
            ),
            HomeEventCard(
              id: 'khobar-season-film',
              title: 'Saudi Film Festival 12',
              dateLabel: '28 May to 31 May',
              tags: ['Cinema', 'Festival'],
              subtitle: 'Framing the Future of Saudi Cinema',
              description:
                  'Screenings, talks, workshops, and industry sessions celebrating Saudi film talent.',
              priceLabel: 'From SAR 120',
              priceFrom: 120,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'khobar-corniche',
              imageUrl: '$_visitImagesBase/image-01.jpeg',
            ),
          ],
        ),
        HomeQuickAccessItem(
          id: 'qatif-season',
          label: 'Qatif Season',
          imageUrl:
              'https://images.unsplash.com/photo-1533900298318-6b8da08a523e?auto=format&fit=crop&w=400&q=80',
          relatedTitle: 'Qatif Season picks',
          relatedSummary: 'Heritage, markets, and coastal family events.',
          relatedEvents: [
            HomeEventCard(
              id: 'qatif-heritage-nights',
              title: 'Qatif Heritage Nights',
              dateLabel: '30 May to 2 Jun',
              tags: ['Heritage', 'Family'],
              subtitle: 'Old town stories and local crafts',
              description:
                  'A seasonal heritage program with traditional crafts, food stalls, and live storytelling.',
              priceLabel: 'Free entry',
              priceFrom: 0,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'khobar-corniche',
              imageUrl:
                  'https://images.unsplash.com/photo-1533900298318-6b8da08a523e?auto=format&fit=crop&w=900&q=80',
            ),
            HomeEventCard(
              id: 'tarout-castle-tour',
              title: 'Tarout Castle Evening Tour',
              dateLabel: '31 May to 31 May',
              tags: ['History', 'Tour'],
              subtitle: 'A guided heritage walk',
              description:
                  'Explore one of Sharqia’s oldest landmarks with a guided evening tour and local stories.',
              priceLabel: 'From SAR 45',
              priceFrom: 45,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'khobar-corniche',
              imageUrl:
                  'https://images.unsplash.com/photo-1539768942893-daf53e448371?auto=format&fit=crop&w=900&q=80',
            ),
          ],
        ),
        HomeQuickAccessItem(
          id: 'ithra-festival',
          label: 'Ithra Festival',
          imageUrl: '$_visitImagesBase/image-05.jpeg',
          relatedTitle: 'Ithra Festival picks',
          relatedSummary: 'Culture, theatre, and creative family moments.',
          relatedEvents: [
            HomeEventCard(
              id: 'ithra-eid-celebration',
              title: 'Eid AlAdha 2026 @Ithra',
              dateLabel: '28 May to 31 May',
              tags: ['Free', 'Festival'],
              subtitle: 'Family Eid celebration at Ithra',
              description:
                  'Celebrate Eid with vibrant spaces, family activities, and cultural experiences at Ithra.',
              priceLabel: 'Free entry',
              priceFrom: 0,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'khobar-corniche',
              imageUrl: '$_visitImagesBase/image-05.jpeg',
            ),
            HomeEventCard(
              id: 'ithra-short-play-related',
              title: 'Ithra Short Play Contest',
              dateLabel: '29 May to 29 May',
              tags: ['Theatre', 'Festival'],
              subtitle: 'Where talent meets the spotlight.',
              description:
                  'Watch emerging theatre performers compete through short, energetic productions.',
              priceLabel: 'From SAR 95',
              priceFrom: 95,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'khobar-corniche',
              imageUrl: '$_visitImagesBase/image-07.jpeg',
            ),
          ],
        ),
        HomeQuickAccessItem(
          id: 'salt-al-bahar',
          label: 'Salt Al Bahar',
          imageUrl: '$_visitImagesBase/image-22.jpeg',
          relatedTitle: 'Salt Al Bahar picks',
          relatedSummary: 'Beach days, dining, and relaxed seaside plans.',
          relatedEvents: [
            HomeEventCard(
              id: 'salt-al-bahar-weekend',
              title: 'Salt Al Bahar Weekend',
              dateLabel: '30 May to 1 Jun',
              tags: ['Beach', 'Dining'],
              subtitle: 'Seaside food and sunset views',
              description:
                  'A relaxed waterfront weekend with beach seating, food concepts, and evening ambience.',
              priceLabel: 'From SAR 60',
              priceFrom: 60,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'half-moon-bay',
              imageUrl: '$_visitImagesBase/image-22.jpeg',
            ),
            HomeEventCard(
              id: 'half-moon-water-activities',
              title: 'Half Moon Water Activities',
              dateLabel: '31 May to 31 May',
              tags: ['Outdoor', 'Family'],
              subtitle: 'A coastal day out',
              description:
                  'Book a light outdoor plan near the water with family-friendly activities and views.',
              priceLabel: 'From SAR 85',
              priceFrom: 85,
              currencyCode: 'SAR',
              bookingDestinationSlug: 'half-moon-bay',
              imageUrl:
                  'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=900&q=80',
            ),
          ],
        ),
      ],
      signInCta: const HomeSignInCta(
        greeting: 'Hello Waleed!',
        title: 'Your Sharqia',
        summary: 'Explore Sharqia based on your travel style and preferences.',
        buttonLabel: 'Sign up or Sign in to your Account',
      ),
      promoBanner: const HomePromoBanner(
        eyebrow: 'Visit Card',
        title: 'Enjoy up to 45% off',
        summary: 'Best deals and offerings to amazing destinations',
        buttonLabel: 'Get it now',
        imageUrl:
            'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/incoming/image-11.jpeg',
      ),
      discoverCards: const [
        HomeNavigationCard(
          id: 'events',
          title: 'Events',
          icon: Icons.confirmation_number_outlined,
          imageUrl:
              'https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?auto=format&fit=crop&w=500&q=80',
        ),
        HomeNavigationCard(
          id: 'see-do',
          title: 'See & Do',
          icon: Icons.explore_outlined,
          imageUrl: '$_visitImagesBase/image-05.jpeg',
        ),
        HomeNavigationCard(
          id: 'deals-offers',
          title: 'Deals & Offers',
          icon: Icons.local_offer_outlined,
          imageUrl:
              'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/incoming/image-04.jpeg',
        ),
        HomeNavigationCard(
          id: 'itineraries',
          title: 'Itineraries',
          icon: Icons.route_outlined,
          imageUrl: '$_visitImagesBase/image-03.jpeg',
        ),
      ],
      categoryItems: const [
        HomeCategoryButton(
          id: 'today',
          label: 'Today',
          icon: Icons.today_outlined,
          color: AppColors.categoryBlue,
        ),
        HomeCategoryButton(
          id: 'this-week',
          label: 'This Week',
          icon: Icons.date_range_outlined,
          color: AppColors.categoryPink,
        ),
        HomeCategoryButton(
          id: 'seasons',
          label: 'Seasons',
          icon: Icons.wb_sunny_outlined,
          color: AppColors.categoryGreen,
        ),
        HomeCategoryButton(
          id: 'entertainment',
          label: 'Entertainment',
          icon: Icons.theater_comedy_outlined,
          color: AppColors.categoryOrange,
        ),
        HomeCategoryButton(
          id: 'experiences',
          label: 'Experiences',
          icon: Icons.auto_awesome_outlined,
          color: AppColors.categoryPurple,
        ),
        HomeCategoryButton(
          id: 'mice',
          label: 'MICE',
          icon: Icons.business_center_outlined,
          color: AppColors.categoryCyan,
        ),
        HomeCategoryButton(
          id: 'concerts',
          label: 'Concerts',
          icon: Icons.music_note_outlined,
          color: AppColors.gold,
        ),
        HomeCategoryButton(
          id: 'nature-outdoor',
          label: 'Nature & Outdoor',
          icon: Icons.terrain_outlined,
          color: AppColors.categoryCoral,
        ),
        HomeCategoryButton(
          id: 'sports',
          label: 'Sports',
          icon: Icons.sports_soccer_outlined,
          color: AppColors.categoryBlue,
        ),
        HomeCategoryButton(
          id: 'wellness',
          label: 'Wellness',
          icon: Icons.spa_outlined,
          color: AppColors.categoryGreen,
        ),
        HomeCategoryButton(
          id: 'stay',
          label: 'Stay',
          icon: Icons.hotel_outlined,
          color: AppColors.categoryYellow,
        ),
        HomeCategoryButton(
          id: 'food',
          label: 'Food',
          icon: Icons.restaurant_outlined,
          color: AppColors.fuchsia,
        ),
        HomeCategoryButton(
          id: 'history-heritage',
          label: 'History & Heritage',
          icon: Icons.account_balance_outlined,
          color: AppColors.categoryOrange,
        ),
        HomeCategoryButton(
          id: 'shopping',
          label: 'Shopping',
          icon: Icons.shopping_bag_outlined,
          color: AppColors.categoryPink,
        ),
        HomeCategoryButton(
          id: 'art-culture',
          label: 'Art & Culture',
          icon: Icons.palette_outlined,
          color: AppColors.categoryPurple,
        ),
      ],
      whatsNew: const [
        HomeEventCard(
          id: 'eid-ithra-2026',
          title: 'Eid AlAdha 2026 @Ithra',
          dateLabel: '28 May to 31 May',
          tags: ['Free', 'Festival'],
          subtitle: 'Family Eid celebration at Ithra',
          description:
              'Enjoy the vibrant space at Ithra to celebrate Eid Al-Adha. Where brings families together and create wonderful memories.',
          priceLabel: 'Free entry',
          priceFrom: 0,
          currencyCode: 'SAR',
          bookingDestinationSlug: 'khobar-corniche',
          imageUrl:
              'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?auto=format&fit=crop&w=900&q=80',
        ),
        HomeEventCard(
          id: 'eid-ajdan-2026',
          title: 'Eid AlAdha 2026 @Ajdan',
          dateLabel: '28 May to 29 May',
          tags: ['Festival'],
          subtitle: 'Festive Eid moments at Ajdan Walk',
          description:
              'Celebrate Eid Al-Adha at Ajdan Walk. Enjoy festive vibes and live unforgettable experiences.',
          priceLabel: 'From SAR 75',
          priceFrom: 75,
          currencyCode: 'SAR',
          bookingDestinationSlug: 'khobar-corniche',
          imageUrl:
              'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      eventsForYou: const [
        HomeEventCard(
          id: 'candlelight-concerts',
          title: 'Candlelight Concerts',
          dateLabel: '29 May to 29 May',
          tags: ['Festival'],
          subtitle: 'An intimate candlelit music night',
          description:
              'A live musical performance illuminated by thousands of candles, creating an intimate and immersive atmosphere.',
          priceLabel: 'From SAR 180',
          priceFrom: 180,
          currencyCode: 'SAR',
          bookingDestinationSlug: 'khobar-corniche',
          imageUrl:
              'https://images.unsplash.com/photo-1506157786151-b8491531f063?auto=format&fit=crop&w=900&q=80',
        ),
        HomeEventCard(
          id: 'off-road-car-gathering',
          title: 'Off Road Car Gathering',
          dateLabel: '8 May to 9 May',
          tags: ['Free', 'Exhibitions'],
          subtitle: 'Adventure vehicles and desert culture',
          description:
              'An exciting gathering for off-road enthusiasts featuring adventure vehicles, desert culture, and thrilling outdoor experiences.',
          priceLabel: 'Free entry',
          priceFrom: 0,
          currencyCode: 'SAR',
          bookingDestinationSlug: 'half-moon-bay',
          imageUrl:
              'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      offers: const [
        HomeOfferCard(
          id: 'grand-hyatt',
          title: 'Grand Hyatt',
          category: 'Accommodation',
          priceLabel: 'Starting from SAR 783',
          oldPriceLabel: 'SAR 930',
          description:
              'Experience world-class luxury at Grand Hyatt, offering elegant accommodations, fine dining, and exceptional hospitality in the heart of Al Khobar.',
          imageUrl:
              'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=900&q=80',
        ),
        HomeOfferCard(
          id: 'jareed-restaurant',
          title: 'Jareed Restaurant',
          category: 'Food',
          priceLabel: 'Starting from SAR 160 per person',
          oldPriceLabel: '',
          description:
              'Where exceptional flavors meet a calm atmosphere, offering a rich dining experience inspired by local tastes in a warm and welcoming setting.',
          imageUrl:
              'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      attractions: const [
        HomeAttractionCard(
          id: 'tarout-castle',
          title: 'Tarout Castle',
          category: 'Places to go',
          badge: 'Popular',
          description:
              'One of the oldest historical landmarks in Sharqia, located on Tarout Island and rich in heritage and cultural significance.',
          imageUrl:
              'https://images.unsplash.com/photo-1539768942893-daf53e448371?auto=format&fit=crop&w=900&q=80',
        ),
        HomeAttractionCard(
          id: 'ithra',
          title: 'Ithra',
          category: 'Places to go',
          badge: 'Popular',
          description:
              'Enjoy a unique family experience filled with adventures and new discoveries designed to spark creativity, inspire imagination, and nurture a passion for learning.',
          imageUrl:
              'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=900&q=80',
        ),
      ],
      experiences: const [
        HomeExperienceCard(
          id: 'couples',
          title: 'Couples',
          imageUrl:
              'https://images.unsplash.com/photo-1516589178581-6cd7833ae3b2?auto=format&fit=crop&w=500&q=80',
        ),
        HomeExperienceCard(
          id: 'families',
          title: 'Families',
          imageUrl:
              'https://images.unsplash.com/photo-1502086223501-7ea6ecd79368?auto=format&fit=crop&w=500&q=80',
        ),
        HomeExperienceCard(
          id: 'kids',
          title: 'Kids',
          imageUrl:
              'https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?auto=format&fit=crop&w=500&q=80',
        ),
        HomeExperienceCard(
          id: 'ladies',
          title: 'Ladies',
          imageUrl:
              'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?auto=format&fit=crop&w=500&q=80',
        ),
      ],
      storeSubtitle: 'Featured products selected for you',
      products: const [
        HomeProductCard(
          id: 't-shirt-dammam-female',
          title: 'T-Shirt Dammam for Female',
          priceLabel: '90 SAR',
          imageUrl:
              'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=600&q=80',
        ),
        HomeProductCard(
          id: 't-shirt-visit-khobar',
          title: 'T-Shirt Visit Al-Khobar',
          priceLabel: '60 SAR',
          imageUrl:
              'https://images.unsplash.com/photo-1503341504253-dff4815485f1?auto=format&fit=crop&w=600&q=80',
        ),
      ],
      storePaymentLink: 'Shop with us using Tabby and Tamara!',
      utilityLinks: const [
        HomeUtilityLink(
          id: 'feedback-destination',
          title: 'Feedback about Destination',
          icon: Icons.feedback_outlined,
        ),
        HomeUtilityLink(
          id: 'travel-guides',
          title: 'Travel Guides',
          icon: Icons.menu_book_outlined,
        ),
        HomeUtilityLink(
          id: 'tourism-call-center',
          title: 'Tourism Call Center',
          icon: Icons.support_agent_outlined,
        ),
      ],
      whatsOn: const [
        HomeWhatsOnCard(
          id: 'khobar-season-2026',
          title: 'Experience Khobar Season 2026',
          description:
              'A citywide celebration bringing together entertainment, culture, and lifestyle across Khobar.',
          linkLabel: 'Learn more',
        ),
        HomeWhatsOnCard(
          id: 'launching-bayfront',
          title: 'Launching BayFront',
          description:
              'A perfect waterfront destination where stunning sea views meet excitement, dining, and family moments.',
          linkLabel: 'Learn more',
        ),
      ],
      social: const [
        HomeSocialLink(
          id: 'instagram',
          platform: 'Instagram',
          handle: 'visitsharqia',
          followers: '90.3K followers',
          icon: Icons.camera_alt_outlined,
        ),
        HomeSocialLink(
          id: 'x',
          platform: 'X',
          handle: 'visitsharqia',
          followers: '72.1K followers',
          icon: Icons.alternate_email_outlined,
        ),
        HomeSocialLink(
          id: 'tiktok',
          platform: 'TikTok',
          handle: 'visitsharqia',
          followers: '180.8K followers',
          icon: Icons.music_video_outlined,
        ),
        HomeSocialLink(
          id: 'snapchat',
          platform: 'Snapchat',
          handle: 'visitsharqia',
          followers: '23.4K followers',
          icon: Icons.chat_bubble_outline_rounded,
        ),
      ],
      footer: const HomeFooterContent(
        poweredBy: 'Powered by visitapp.sa',
        addBusinessTitle: 'Add your business',
        addBusinessSubtitle: 'Sign up or refer a business',
        ratingTitle: "Rate your 'Visit' app experience",
        ratingSubtitle: 'Help us to improve your Visit experience!',
        ratingOptions: [
          'Love it!',
          'Like it',
          'Not Mind',
          "Don't Like",
          'Poor',
        ],
        partnerLogosLabel: 'Partner logos',
        copyright: 'Copyright @2026 visitapp.sa. All rights reserved.',
        appVersion: 'App version 1.1.1',
        privacyPolicy: 'Privacy Policy',
      ),
      labels: const HomeTextLabels(
        discoverMoreTitle: 'Discover More...',
        categoriesTitle: 'Categories',
        whatsNewTitle: "What's New",
        eventsForYouTitle: 'Events for you',
        exploreOffersTitle: 'Explore Offers',
        exploreAttractionsTitle: 'Explore Attractions',
        findExperienceTitle: 'Find your experience',
        visitStoreTitle: 'Visit Store',
        whatsOnTitle: "What's on",
        viewAllLabel: 'View all',
        followLabel: 'Follow',
        socialTitle: 'Stay tuned!',
        socialHeadline: 'Exciting things Ahead!',
        socialSubtitle: 'Follow us for more...',
        preparedActionMessage:
            'This listing page is prepared for future navigation.',
      ),
    );
  }
}
