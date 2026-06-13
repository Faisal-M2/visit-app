/// A piece of text available in both supported app locales. Curated camping
/// content is bilingual in-model (a fixed partner list) rather than fetched, so
/// it ships its own translations instead of going through the CMS for now.
class LocalizedText {
  const LocalizedText(this.en, this.ar);

  final String en;
  final String ar;

  /// Returns the string for [localeCode] ('ar' → Arabic, anything else → English).
  String call(String localeCode) => localeCode == 'ar' ? ar : en;
}

/// A bookable desert camping experience offered through the Kashet partner
/// section on the home page. Curated content for now (a fixed partner list);
/// can move to the CMS later like other content types.
class CampingTrip {
  const CampingTrip({
    required this.id,
    required this.title,
    required this.location,
    required this.description,
    required this.imageUrl,
    required this.priceFrom,
    required this.tags,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText location;
  final LocalizedText description;
  final String imageUrl;

  /// Price in SAR; formatted per-locale via the `camping.priceFrom` key.
  final int priceFrom;
  final List<LocalizedText> tags;

  /// Eastern Region desert camps. Images degrade to a gradient if unavailable.
  static const List<CampingTrip> samples = [
    CampingTrip(
      id: 'jafurah-dunes',
      title: LocalizedText('Jafurah Dunes Overnight', 'مبيت في كثبان الجافورة'),
      location: LocalizedText(
        'Jafurah Sands, Eastern Province',
        'رمال الجافورة، المنطقة الشرقية',
      ),
      description: LocalizedText(
        'Spend a night among the golden dunes of the Jafurah desert on the '
            'edge of the Empty Quarter. Includes a private tent, a traditional '
            'Saudi dinner around the fire, stargazing, and sunrise over the sands.',
        'اقضِ ليلة بين كثبان الجافورة الذهبية على أطراف الربع الخالي. تشمل '
            'خيمة خاصة وعشاءً سعودياً تقليدياً حول النار ومراقبة النجوم وشروق '
            'الشمس فوق الرمال.',
      ),
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0b/Dune_beauty_%288398807375%29.jpg/960px-Dune_beauty_%288398807375%29.jpg',
      priceFrom: 450,
      tags: [
        LocalizedText('Overnight', 'مبيت'),
        LocalizedText('Dunes', 'كثبان'),
        LocalizedText('Stargazing', 'مراقبة النجوم'),
      ],
    ),
    CampingTrip(
      id: 'half-moon-bay-dunes',
      title: LocalizedText('Half Moon Bay Dunes Camp', 'مخيم كثبان نصف القمر'),
      location: LocalizedText(
        'Half Moon Bay, Al Khobar',
        'خليج نصف القمر، الخبر',
      ),
      description: LocalizedText(
        'Coastal desert camping where the dunes meet the Arabian Gulf. '
            'Includes a beachside tent, dune buggy ride, barbecue dinner, and '
            'morning kayaking on the bay.',
        'تخييم صحراوي ساحلي حيث تلتقي الكثبان بالخليج العربي. يشمل خيمة على '
            'الشاطئ وجولة بعربة الكثبان وعشاء شواء والتجديف صباحاً في الخليج.',
      ),
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5c/Rub_al_khali_sunset_Nov_2007.jpg/960px-Rub_al_khali_sunset_Nov_2007.jpg',
      priceFrom: 520,
      tags: [
        LocalizedText('Coastal', 'ساحلي'),
        LocalizedText('Family', 'عائلي'),
        LocalizedText('Adventure', 'مغامرة'),
      ],
    ),
    CampingTrip(
      id: 'al-ahsa-sands',
      title: LocalizedText(
        'Al Ahsa Oasis Desert Night',
        'ليلة صحراوية في واحة الأحساء',
      ),
      location: LocalizedText(
        'Al Ahsa Oasis, Eastern Province',
        'واحة الأحساء، المنطقة الشرقية',
      ),
      description: LocalizedText(
        'An overnight camp beside the palm groves and rolling sands of Al '
            'Ahsa. Includes a heritage tent, local oasis dinner, camel ride, and '
            'a guided walk through the dunes at dawn.',
        'مخيم ليلي بجوار بساتين النخيل وكثبان الأحساء. يشمل خيمة تراثية '
            'وعشاءً محلياً في الواحة وركوب الجمال وجولة إرشادية بين الكثبان عند '
            'الفجر.',
      ),
      imageUrl:
          'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c4/Al-Ahsa_Palm_Oasis_2023.jpg/960px-Al-Ahsa_Palm_Oasis_2023.jpg',
      priceFrom: 380,
      tags: [
        LocalizedText('Heritage', 'تراث'),
        LocalizedText('Oasis', 'واحة'),
        LocalizedText('Camel ride', 'ركوب الجمال'),
      ],
    ),
  ];
}
