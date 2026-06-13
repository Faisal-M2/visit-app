/*
 * Seeds the 30 real Sharqia Event Calendar (June 2026) events into the
 * bundled home-content translation files, following the visit-app design:
 *   assets/translations/en.json  -> homeContent.whatsNew / eventsForYou
 *   assets/translations/ar.json  -> homeContent.whatsNew / eventsForYou
 *
 * Data-only: each event is tagged with its calendar category + paid flag.
 * Images are direct stock URLs for now (to be swapped for real photos later).
 * Re-runnable: it fully replaces whatsNew + eventsForYou each run.
 *
 * Optional detail fields — durationLabel, arrivalTime, ageRestriction, parking —
 * are emitted ONLY for events whose source actually states them (the 13th tuple
 * element, an object of [en, ar] pairs). The June 2026 calendar lists none of
 * these for any event, so none are added — they are never fabricated. When a
 * future source provides one, add it to that event's `extras` and it appears.
 */
const fs = require('fs');
const path = require('path');

const catEn = {
  entertainment: 'Entertainment',
  sport: 'Sports',
  culture: 'Culture',
  mice: 'MICE',
  nature_adventure: 'Nature & Adventure',
  experience: 'Experience',
};
const catAr = {
  entertainment: 'ترفيه',
  sport: 'رياضة',
  culture: 'ثقافة وتراث',
  mice: 'فعاليات الأعمال',
  nature_adventure: 'طبيعة ومغامرات',
  experience: 'تجربة',
};
const cityEn = { khobar: 'Al Khobar', dammam: 'Dammam', qatif: 'Qatif', jubail: 'Jubail', rasTanura: 'Ras Tanura' };
const cityAr = { khobar: 'الخبر', dammam: 'الدمام', qatif: 'القطيف', jubail: 'الجبيل', rasTanura: 'رأس تنورة' };

const PAID_EN = 'Paid';
const PAID_AR = 'يوجد رسوم';
const PRICE_EN = 'Ticketed';
const PRICE_AR = 'يوجد رسوم';

// Real event images uploaded to the Supabase bucket, keyed by event slug.
// Takes precedence over the placeholder URL in each event tuple below.
// Add a slug -> filename entry here as more images are confirmed in the bucket.
const IMG_BASE =
  'https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/events/';
const IMAGE_OVERRIDES = {
  'adam-concert': 'Adam-Concertpng.png',
  'loopagoon-water-park': 'Loopagoon-Water-Park.png',
  'sensas': 'SENSAS.png',
  'saudi-film-festival': 'Saudi-Film-Festival.png',
  'qatif-cinema': 'Qatif-Cinema.png',
  'abdulaziz-aldhuwaihi-concert': 'Abdulaziz-Aldhuwaihi-Concert.png',
  'joy-town-eid': 'Joy-Town-Eid.jpeg.png',
  'go-4-fun': 'Go-4-Fun.png',
  'mahara-karting': 'Mahara-Karting.png',
  'my-space': 'My-Space.png',
  'heritage-village': 'Heritage-Village.png',
  'dyno-climbing': 'DYNO-Climbing.png',
  'jubail-waves-academy': 'Jubail-Waves-Academy.png',
  'jawhara-club': 'Jawhara-Club.png',
  'mangrove-eco-park': 'Mangrove-Eco-Park.png',
  'enigma-escape-games': 'Enigma-Escape-Games.png',
  'paw-patrol-show': 'Paw-Patrol.png',
  'momentum-adventure-park': 'Momentum-Adventure.png',
  'sea-trip-marassi-gulf': 'Sea-Trip.png',
  'ai-applications-forum': 'Applictions-AI.png',
  'karaoke-night-english': 'karaoke-Night.png',
  'miramar-beach-club': 'MiraMar-Baech.png',
  'supply-chain-conference': 'Supply-chain.png',
  'who-killed-matt-mazloom': 'Who-killed-Matt-Mazloom.png',
  'tasheel-forum': 'Tasheel%20Forum%20%26%20Exhib.png',
  'hoop': 'Hoop.png',
  'playtopia': 'Playtopia.png',
  'jam-zaberi-improv-comedy': 'Jam-Zaberi-Import-Comedy.png',
  'intercontinental-beach': 'intercontinental-beach.png',
  '180-beach-female': '180-beach-female.png',
};

// Square brand logos for the events list card, keyed by slug -> bucket filename.
// Empty until logos are provided; add `slug: 'File.png'` entries as they arrive.
const LOGOS = {
  'saudi-film-festival': 'Logos/ithra.png',
};

// Event time ranges from the SDA calendar, keyed by slug. [en, ar].
// Surfaced only on the event detail (mapped onto durationLabel) — not the card.
const TIMES = {
  'saudi-film-festival': ['7:00 pm - 11:00 pm', '7:00 مساءً - 11:00 مساءً'],
  'qatif-cinema': ['5:00 pm - 1:00 am', '5:00 مساءً - 1:00 صباحاً'],
  'abdulaziz-aldhuwaihi-concert': ['10:00 pm - 2:00 am', '10:00 مساءً - 2:00 صباحاً'],
  'jam-zaberi-improv-comedy': ['6:00 pm - 7:30 pm', '6:00 مساءً - 7:30 مساءً'],
  'paw-patrol-show': ['5:30 pm - 11:00 pm', '5:30 مساءً - 11:00 مساءً'],
  'joy-town-eid': ['4:00 pm - 12:00 am', '4:00 مساءً - 12:00 صباحاً'],
  'who-killed-matt-mazloom': ['7:45 pm - 9:00 pm', '7:45 مساءً - 9:00 مساءً'],
  'adam-concert': ['7:00 pm - 10:00 pm', '7:00 مساءً - 10:00 مساءً'],
  'tasheel-forum': ['9:00 am - 10:00 pm', '9:00 صباحاً - 10:00 مساءً'],
  'ai-applications-forum': ['9:00 am - 10:00 pm', '9:00 صباحاً - 10:00 مساءً'],
  'supply-chain-conference': ['8:00 am - 4:30 pm', '8:00 صباحاً - 4:30 مساءً'],
  'karaoke-night-english': ['8:00 pm - 9:15 pm', '8:00 مساءً - 9:15 مساءً'],
  'momentum-adventure-park': ['3:00 pm - 11:00 pm', '3:00 مساءً - 11:00 مساءً'],
  'go-4-fun': ['3:00 pm - 11:00 pm', '3:00 مساءً - 11:00 مساءً'],
  'mahara-karting': ['3:00 pm - 11:00 pm', '3:00 مساءً - 11:00 مساءً'],
  'miramar-beach-club': ['7:00 am - 11:00 pm', '7:00 صباحاً - 11:00 مساءً'],
  'playtopia': ['3:00 pm - 11:00 pm', '3:00 مساءً - 11:00 مساءً'],
  'my-space': ['3:00 pm - 12:00 am', '3:00 مساءً - 12:00 صباحاً'],
  'heritage-village': ['12:00 pm - 12:00 am', '12:00 ظهراً - 12:00 صباحاً'],
  'dyno-climbing': ['4:00 pm - 11:00 pm', '4:00 مساءً - 11:00 مساءً'],
  'sensas': ['9:00 am - 1:00 am', '9:00 صباحاً - 1:00 صباحاً'],
  'jubail-waves-academy': ['8:00 am - 11:00 am, 3:00 pm - 8:00 pm', '8:00 صباحاً - 11:00 صباحاً، 3:00 مساءً - 8:00 مساءً'],
  'jawhara-club': ['5:00 am - 8:00 am, 5:00 pm - 10:00 pm', '5:00 صباحاً - 8:00 صباحاً، 5:00 مساءً - 10:00 مساءً'],
  'sea-trip-marassi-gulf': ['As per Reservation', 'حسب الحجز'],
  'mangrove-eco-park': ['9:00 am - 4:00 pm', '9:00 صباحاً - 4:00 مساءً'],
  'hoop': ['3:30 pm - 12:00 am', '3:30 مساءً - 12:00 صباحاً'],
  'enigma-escape-games': ['2:00 pm - 11:15 pm', '2:00 مساءً - 11:15 مساءً'],
  'loopagoon-water-park': ['1:00 pm - 9:00 pm', '1:00 مساءً - 9:00 مساءً'],
  'intercontinental-beach': ['8:00 am - 6:00 pm', '8:00 صباحاً - 6:00 مساءً'],
  '180-beach-female': ['10:00 am - 6:00 pm', '10:00 صباحاً - 6:00 مساءً'],
};

// id, cat, city, image, dateEn/dateAr, titleEn/titleAr, venueEn/venueAr, descEn/descAr
const events = [
  ['saudi-film-festival','culture','khobar','https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?auto=format&fit=crop&w=900&q=80',
    '26 June - 2 July 2026','26 يونيو - 2 يوليو 2026','Saudi Film Festival','مهرجان أفلام السعودية','Ithra','إثراء',
    'The 12th Saudi Film Festival — screenings, awards and talks at Ithra.','الدورة الـ12 من مهرجان أفلام السعودية في إثراء بالخبر.'],
  ['qatif-cinema','entertainment','qatif','https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?auto=format&fit=crop&w=900&q=80',
    '1 - 14 June 2026','1 - 14 يونيو 2026','Qatif Cinema','سينما القطيف','Al Majidiyah','المجيدية',
    'Community cinema experience in Al Majidiyah, Qatif.','تجربة سينما مجتمعية في المجيدية بالقطيف.'],
  ['abdulaziz-aldhuwaihi-concert','entertainment','khobar','https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?auto=format&fit=crop&w=900&q=80',
    '12 June 2026','12 يونيو 2026','Abdulaziz Aldhuwaihi Concert','حفل الفنان عبدالعزيز الضويحي','Khobar Arena','الخبر أرينا',
    'Live concert by Saudi artist Abdulaziz Aldhuwaihi at Khobar Arena.','حفل غنائي للفنان عبدالعزيز الضويحي في الخبر أرينا.'],
  ['jam-zaberi-improv-comedy','entertainment','khobar','https://images.unsplash.com/photo-1503095396549-807759245b35?auto=format&fit=crop&w=900&q=80',
    '8 June 2026','8 يونيو 2026','Jam Zaberi Improv Comedy','(جام) كوميديا الإرتجال','Fantakah Theater','مسرح فنتكة',
    'Improv comedy show by Jam Zaberi at Fantakah Theater.','عرض كوميديا ارتجالية في مسرح فنتكة بالخبر.'],
  ['paw-patrol-show','entertainment','khobar','https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?auto=format&fit=crop&w=900&q=80',
    '1 - 6 June 2026','1 - 6 يونيو 2026','Paw Patrol Show','عروض باو باترول','Dhahran Mall','الظهران مول',
    'Live Paw Patrol kids show at Dhahran Mall.','عرض باو باترول للأطفال في الظهران مول.'],
  ['joy-town-eid','entertainment','khobar','https://images.unsplash.com/photo-1530103862676-de8c9debad1d?auto=format&fit=crop&w=900&q=80',
    '1 - 8 June 2026','1 - 8 يونيو 2026','Joy Town Eid','عيد جوي تاون','Half Moon Beach','شاطئ نصف القمر',
    'Joy Town Eid festivities by the sea at Half Moon Beach.','احتفالات عيد جوي تاون على شاطئ نصف القمر.'],
  ['who-killed-matt-mazloom','entertainment','khobar','https://images.unsplash.com/photo-1507924538820-ede94a04019d?auto=format&fit=crop&w=900&q=80',
    '11 June 2026','11 يونيو 2026','Who Killed Matt Mazloom','من قتل مات مازلوم','Fantakah Theater','مسرح فنتكة',
    'Interactive mystery theatre show at Fantakah Theater.','عرض مسرحي تفاعلي غامض في مسرح فنتكة.'],
  ['adam-concert','entertainment','khobar','https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/events/image2578-4.png',
    '12 June 2026','12 يونيو 2026','Adam Concert','حفل الفنان آدم','Khobar Arena','الخبر أرينا',
    'Live concert by the artist Adam at Khobar Arena.','حفل غنائي للفنان آدم في الخبر أرينا.'],
  ['tasheel-forum','mice','dammam','https://images.unsplash.com/photo-1505373877841-8d25f7d46678?auto=format&fit=crop&w=900&q=80',
    '10 June 2026','10 يونيو 2026','Tasheel Forum & Exhibition','ملتقى ومعرض تسهيل','Sharqia Chamber','غرفة الشرقية',
    'Tasheel forum and exhibition at the Sharqia Chamber.','ملتقى ومعرض تسهيل في غرفة الشرقية بالدمام.'],
  ['ai-applications-forum','mice','dammam','https://images.unsplash.com/photo-1518770660439-4636190af475?auto=format&fit=crop&w=900&q=80',
    '22 June 2026','22 يونيو 2026','Applications of AI Forum','ملتقى استخدامات الذكاء الاصطناعي','Sharqia Chamber','غرفة الشرقية',
    'Forum on applications of artificial intelligence at the Sharqia Chamber.','ملتقى استخدامات الذكاء الاصطناعي في غرفة الشرقية.'],
  ['supply-chain-conference','mice','dammam','https://images.unsplash.com/photo-1540575467063-178a50c2df87?auto=format&fit=crop&w=900&q=80',
    '15 - 16 June 2026','15 - 16 يونيو 2026','Supply Chain and Procurement Conference','مؤتمر سلاسل الإمداد والمشتريات','Sheraton Hotel','فندق شيراتون',
    'Two-day supply chain and procurement conference at Sheraton Dammam.','مؤتمر سلاسل الإمداد والمشتريات لمدة يومين في شيراتون الدمام.'],
  ['karaoke-night-english','entertainment','khobar','https://images.unsplash.com/photo-1516280440614-37939bbacd81?auto=format&fit=crop&w=900&q=80',
    '12 June 2026','12 يونيو 2026','Karaoke Night (English)','ليلة الكاريوكي (انجليزي)','Fantakah Theater','مسرح فنتكة',
    'English karaoke night at Fantakah Theater.','ليلة كاريوكي باللغة الإنجليزية في مسرح فنتكة.'],
  ['momentum-adventure-park','entertainment','dammam','https://images.unsplash.com/photo-1566140967404-b8b3932483f5?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Momentum Adventure Park','مركز مومنتوم للترفيه','Al Nada','حي الندى',
    'Indoor adventure and entertainment park in Al Nada, Dammam.','مركز مغامرات وترفيه داخلي في حي الندى بالدمام.'],
  ['go-4-fun','entertainment','khobar','https://images.unsplash.com/photo-1571902943202-507ec2618e8f?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Go 4 Fun','جو فور فن','Amwaj Mall','مجمع الأمواج',
    'Trampoline and non-stop fun park at Amwaj Mall, Khobar.','مدينة ترامبولين وألعاب في مجمع الأمواج بالخبر.'],
  ['mahara-karting','sport','dammam','https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Mahara Karting','مهارة كارتينج','Al Basatin','حي البساتين',
    'Go-karting track in Al Basatin, Dammam.','حلبة كارتينج في حي البساتين بالدمام.'],
  ['miramar-beach-club','experience','khobar','https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','MiraMar Beach Club','شاطئ ميرامار','Palm Beach Resort','منتجع شاطئ النخيل',
    'Beach club tasting experience at Palm Beach Resort, Khobar.','تجربة نادٍ شاطئي في منتجع شاطئ النخيل بالخبر.'],
  ['playtopia','entertainment','dammam','https://images.unsplash.com/photo-1577896851231-70ef18881754?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Playtopia','بلي توبيا','Ash Shulah','حي الشعلة',
    'Indoor play and entertainment center in Ash Shulah, Dammam.','مركز ألعاب وترفيه داخلي في حي الشعلة بالدمام.'],
  ['my-space','entertainment','khobar','https://images.unsplash.com/photo-1511882150382-421056c89033?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','My Space','ماي سبيس','Khobar City Walk','الخبر سيتي ووك',
    'Family entertainment center at Khobar City Walk.','مركز ترفيه عائلي في الخبر سيتي ووك.'],
  ['heritage-village','culture','dammam','https://images.unsplash.com/photo-1547234935-80c7145ec969?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Heritage Village','القرية الشعبية','AlShati','حي الشاطئ',
    'Traditional heritage village showcasing local culture in AlShati, Dammam.','قرية تراثية تعرض الثقافة المحلية في حي الشاطئ بالدمام.'],
  ['dyno-climbing','nature_adventure','dammam','https://images.unsplash.com/photo-1522163182402-834f871fd851?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','DYNO Climbing','داينو للتسلق','Al Nahdah','حي النهضة',
    'Indoor climbing walls and bouldering in Al Nahdah, Dammam.','جدران تسلق داخلية في حي النهضة بالدمام.'],
  ['sensas','entertainment','khobar','https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/events/SENSAS.png',
    'During June 2026','خلال شهر يونيو 2026','SENSAS','سينساس','Awan Gallery','أوان غاليري',
    'Multi-sensory experience at Awan Gallery, Khobar.','تجربة حسية متعددة في أوان غاليري بالخبر.'],
  ['jubail-waves-academy','sport','jubail','https://images.unsplash.com/photo-1553284965-83fd3e82fa5a?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Jubail Waves Academy','أمواج الجبيل للفروسية','Al Fasl','حي الفصل',
    'Equestrian academy sessions in Al Fasl, Jubail.','حصص فروسية في حي الفصل بالجبيل.'],
  ['jawhara-club','nature_adventure','khobar','https://images.unsplash.com/photo-1551884170-09fb70a3a2ed?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Jawhara Club','نادي الجوهرة للفروسية','Aziziah Beach','شاطئ العزيزية',
    'Horse riding by the sea at Aziziah Beach, Khobar.','ركوب الخيل على شاطئ العزيزية بالخبر.'],
  ['sea-trip-marassi-gulf','entertainment','khobar','https://images.unsplash.com/photo-1544551763-46a013bb70d5?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Sea Trip - Marassi Gulf','رحلة بحرية - مراسي الخليج','Half Moon Beach','شاطئ نصف القمر',
    'Gulf sea trips and cruises from Half Moon Beach (by reservation).','رحلات بحرية في الخليج من شاطئ نصف القمر (حسب الحجز).'],
  ['mangrove-eco-park','nature_adventure','rasTanura','https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Mangrove Eco Park','منتزه المانجروف البيئي','Mangrove Eco Park','غابات المانجروف',
    'Eco park and mangrove forest walks in Ras Tanura.','منتزه بيئي وممرات بين غابات المانجروف في رأس تنورة.'],
  ['hoop','entertainment','dammam','https://images.unsplash.com/photo-1493711662062-fa541adb3fc8?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Hoop','هووب','Al Faisaliyah','حي الفيصلية',
    'Entertainment center in Al Faisaliyah, Dammam.','مركز ترفيه في حي الفيصلية بالدمام.'],
  ['enigma-escape-games','nature_adventure','khobar','https://images.unsplash.com/photo-1511512578047-dfb367046420?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Enigma Escape Games','مركز غرف المتاهة','Shorofat Park','شرفات بارك',
    'Escape room and maze games at Shorofat Park, Khobar.','غرف هروب وألعاب متاهة في شرفات بارك بالخبر.'],
  ['loopagoon-water-park','entertainment','khobar','https://vdsuwbpvpdzdmmexmgzz.supabase.co/storage/v1/object/public/visit-images/events/image5469.png',
    'During June 2026','خلال شهر يونيو 2026','Loopagoon Water Park','حديقة لووباجوون المائية','Half Moon Beach','شاطئ نصف القمر',
    'Water park at Half Moon Beach, Khobar.','حديقة مائية على شاطئ نصف القمر بالخبر.'],
  ['intercontinental-beach','entertainment','jubail','https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','Intercontinental Beach','شاطئ الانتركونتيننتال','Intercontinental Hotel','فندق الانتركونتيننتال',
    'Beach day access at the Intercontinental Hotel, Jubail.','يوم شاطئي في فندق الانتركونتيننتال بالجبيل.'],
  ['180-beach-female','entertainment','khobar','https://images.unsplash.com/photo-1505228395891-9a51e7e86bf6?auto=format&fit=crop&w=900&q=80',
    'During June 2026','خلال شهر يونيو 2026','180 Beach (Female)','شاطئ 180 (نسائي)','Aziziah Beach','شاطئ العزيزية',
    'Ladies-only beach at Aziziah Beach, Khobar.','شاطئ مخصص للسيدات في شاطئ العزيزية بالخبر.'],
];

// Optional detail fields, emitted only when the source provides them.
// Each value in `extras` is an [en, ar] pair; empty/missing ones are skipped.
const OPTIONAL_FIELDS = ['durationLabel', 'arrivalTime', 'ageRestriction', 'parking'];

function buildCard(e, locale) {
  const [id, cat, city, tupleImg, dateEn, dateAr, titleEn, titleAr, venueEn, venueAr, descEn, descAr, extras] = e;
  const isAr = locale === 'ar';
  const img = IMAGE_OVERRIDES[id] ? IMG_BASE + IMAGE_OVERRIDES[id] : tupleImg;
  const card = {
    id,
    title: isAr ? titleAr : titleEn,
    dateLabel: isAr ? dateAr : dateEn,
    tags: isAr ? [catAr[cat], PAID_AR] : [catEn[cat], PAID_EN],
    subtitle: isAr ? `${venueAr} — ${cityAr[city]}` : `${venueEn} — ${cityEn[city]}`,
    description: isAr ? descAr : descEn,
    priceLabel: isAr ? PRICE_AR : PRICE_EN,
    priceFrom: 0,
    currencyCode: 'SAR',
    bookingDestinationSlug: '',
    imageUrl: img,
  };
  // Event time range from the calendar — shown only on the detail (durationLabel).
  const time = TIMES[id];
  if (time) card.durationLabel = isAr ? time[1] : time[0];
  // Square brand logo for the events list card, when provided.
  if (LOGOS[id]) card.logoUrl = IMG_BASE + LOGOS[id];
  // Only attach optional fields that the source actually states — never invent.
  if (extras) {
    for (const key of OPTIONAL_FIELDS) {
      const pair = extras[key];
      if (!pair) continue;
      const value = isAr ? pair[1] : pair[0];
      if (value != null && String(value).trim() !== '') card[key] = value;
    }
  }
  return card;
}

const FEATURED = ['saudi-film-festival', 'qatif-cinema', 'abdulaziz-aldhuwaihi-concert'];

function writeLocale(locale) {
  const file = path.join(__dirname, '..', 'assets', 'translations', `${locale}.json`);
  const raw = fs.readFileSync(file, 'utf8');
  const hadCRLF = raw.includes('\r\n');
  const hadTrailingNewline = raw.endsWith('\n');
  const data = JSON.parse(raw);

  data.homeContent = data.homeContent || {};
  data.homeContent.whatsNew = events.map((e) => buildCard(e, locale));
  data.homeContent.eventsForYou = events
    .filter((e) => FEATURED.includes(e[0]))
    .map((e) => buildCard(e, locale));

  let out = JSON.stringify(data, null, 2);
  if (hadTrailingNewline) out += '\n';
  if (hadCRLF) out = out.replace(/\n/g, '\r\n');
  fs.writeFileSync(file, out, 'utf8');
  console.log(`${locale}.json -> whatsNew: ${data.homeContent.whatsNew.length}, eventsForYou: ${data.homeContent.eventsForYou.length}`);
}

writeLocale('en');
writeLocale('ar');
console.log('Done. Total events:', events.length);
