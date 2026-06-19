class FallbackUrls {
  static const Map<String, String> _urls = {
    // ─── Featured events (homeContent.featured) ──────────────────────────
    'saudi-film-festival-12':
        'https://www.ithra.com/en/events/saudi-film-festival',
    'ithra-short-play-contest': 'https://www.ithra.com',

    // ─── Khobar Season picks ─────────────────────────────────────────────
    'khobar-season-waterfront':
        'https://www.google.com/search?q=Khobar+Waterfront+Nights',
    'khobar-season-film':
        'https://www.ithra.com/en/events/saudi-film-festival',

    // ─── Qatif Season picks ──────────────────────────────────────────────
    'qatif-heritage-nights':
        'https://www.google.com/search?q=Qatif+Heritage+Nights',
    'tarout-castle-tour':
        'https://www.google.com/search?q=Tarout+Castle+Evening+Tour',

    // ─── Ithra Festival picks ────────────────────────────────────────────
    'ithra-eid-celebration':
        'https://www.ithra.com',
    'ithra-short-play-related':
        'https://www.ithra.com',

    // ─── Salt Al Bahar picks ─────────────────────────────────────────────
    'salt-al-bahar-weekend': 'https://saltalbahar.com/',
    'half-moon-water-activities':
        'https://www.google.com/search?q=Half+Moon+Water+Activities',

    // ─── mobile_events (What's New / Events For You) ─────────────────────
    'saudi-film-festival':
        'https://www.ithra.com/en/events/saudi-film-festival',
    'qatif-cinema': 'https://www.google.com/search?q=Qatif+Cinema',
    'abdulaziz-aldhuwaihi-concert': 'https://www.ticketmx.com',
    'jam-zaberi-improv-comedy':
        'https://www.google.com/search?q=Jam+Zaberi+Improv+Comedy',
    'paw-patrol-show': 'https://dhahranmall.com',
    'joy-town-eid':
        'https://www.google.com/search?q=Joy+Town+Eid+Half+Moon+Beach',
    'who-killed-matt-mazloom':
        'https://www.google.com/search?q=Who+Killed+Matt+Mazloom',
    'adam-concert': 'https://www.ticketmx.com',
    'tasheel-forum': 'https://www.chamber.org.sa',
    'ai-applications-forum': 'https://www.chamber.org.sa',
    'supply-chain-conference': 'https://www.chamber.org.sa',
    'karaoke-night-english':
        'https://www.google.com/search?q=Karaoke+Night+Fantakah',
    'momentum-adventure-park':
        'https://www.google.com/search?q=Momentum+Adventure+Park+Dammam',
    'go-4-fun': 'https://www.google.com/search?q=Go+4+Fun+Khobar',
    'mahara-karting': 'https://www.google.com/search?q=Mahara+Karting',
    'miramar-beach-club':
        'https://www.google.com/search?q=MiraMar+Beach+Club+Khobar',
    'playtopia': 'https://www.google.com/search?q=Playtopia+Dammam',
    'my-space': 'https://www.google.com/search?q=My+Space+Khobar+City+Walk',
    'heritage-village':
        'https://www.google.com/search?q=Heritage+Village+Dammam',
    'dyno-climbing':
        'https://www.google.com/search?q=Dyno+Climbing+Dammam',
    'sensas': 'https://www.google.com/search?q=Sensas+Khobar',
    'jubail-waves-academy':
        'https://www.google.com/search?q=Jubail+Waves+Academy',
    'jawhara-club':
        'https://www.google.com/search?q=Jawhara+Club+Khobar',
    'sea-trip-marassi-gulf':
        'https://www.google.com/search?q=Sea+Trip+Marassi+Gulf',
    'mangrove-eco-park':
        'https://www.google.com/search?q=Mangrove+Eco+Park+Ras+Tanura',
    'hoop': 'https://www.google.com/search?q=Hoop+Entertainment+Dammam',
    'enigma-escape-games':
        'https://www.google.com/search?q=Enigma+Escape+Games+Khobar',
    'loopagoon-water-park': 'https://www.loopagoon.com',
    'intercontinental-beach': 'https://www.ihg.com',
    '180-beach-female':
        'https://www.google.com/search?q=180+Beach+Khobar+Female',

    // ─── Destinations ─────────────────────────────────────────────────────
    'khobar-corniche':
        'https://www.google.com/search?q=Khobar+Corniche+Waterfront',
    'ithra': 'https://www.ithra.com',
    'half-moon-beach':
        'https://www.google.com/search?q=Half+Moon+Beach+Khobar',
    'salt-al-bahar': 'https://saltalbahar.com/',
  };

  static String? getUrl(String slug) {
    // Exact match first
    if (_urls.containsKey(slug)) return _urls[slug];

    // Prefix-based fallbacks
    if (slug.startsWith('ithra')) return 'https://www.ithra.com';
    if (slug.contains('half-moon')) {
      return 'https://www.google.com/search?q=Half+Moon+Beach+Khobar';
    }

    return null;
  }
}
