import 'dart:convert';
import 'dart:io';

void main() {
  final enFile = File('assets/translations/en.json');
  final arFile = File('assets/translations/ar.json');
  
  if (!enFile.existsSync() || !arFile.existsSync()) return;
  
  final Map<String, dynamic> enData = jsonDecode(enFile.readAsStringSync());
  final Map<String, dynamic> arData = jsonDecode(arFile.readAsStringSync());

  final enMissions = {
    "m1_title": "Save 1 place to favorites",
    "m1_desc": "Find a place you like and tap the heart icon.",
    "m2_title": "Save 3 places to favorites",
    "m2_desc": "Save at least 3 places to your favorites.",
    "m3_title": "Save 10 places to favorites",
    "m3_desc": "Become a super fan by saving 10 places.",
    "m4_title": "Add 1 place to your trip",
    "m4_desc": "Start planning by adding a place to a trip.",
    "m5_title": "Add 5 places to your trip",
    "m5_desc": "Build a full itinerary with 5 places."
  };

  final arMissions = {
    "m1_title": "احفظ مكان واحد في المفضلة",
    "m1_desc": "ابحث عن مكان يعجبك واضغط على أيقونة القلب.",
    "m2_title": "احفظ 3 أماكن في المفضلة",
    "m2_desc": "احفظ على الأقل 3 أماكن في مفضلتك.",
    "m3_title": "احفظ 10 أماكن في المفضلة",
    "m3_desc": "كن معجباً كبيراً واحفظ 10 أماكن.",
    "m4_title": "أضف مكان واحد لرحلتك",
    "m4_desc": "ابدأ التخطيط بإضافة مكان لرحلتك.",
    "m5_title": "أضف 5 أماكن لرحلتك",
    "m5_desc": "قم ببناء مسار رحلة كامل بـ 5 أماكن."
  };

  final enRewards = {
    "r1_title": "5% Discount",
    "r1_desc": "Use this on your next booking.",
    "r2_title": "10% Discount",
    "r2_desc": "Save 10% on events or bookings.",
    "r3_title": "Free Event Ticket",
    "r3_desc": "Get a free ticket to a local event.",
    "r4_title": "Free Coffee",
    "r4_desc": "Enjoy a free coffee at our partner cafes.",
    "r5_title": "VIP Museum Pass",
    "r5_desc": "Skip the line and enter for free."
  };

  final arRewards = {
    "r1_title": "خصم 5%",
    "r1_desc": "استخدم هذا الخصم في حجزك القادم.",
    "r2_title": "خصم 10%",
    "r2_desc": "وفر 10% على الفعاليات أو الحجوزات.",
    "r3_title": "تذكرة فعالية مجانية",
    "r3_desc": "احصل على تذكرة مجانية لفعالية محلية.",
    "r4_title": "قهوة مجانية",
    "r4_desc": "استمتع بقهوة مجانية في مقاهينا الشريكة.",
    "r5_title": "تذكرة VIP للمتحف",
    "r5_desc": "تخطى الطابور وادخل مجاناً."
  };

  final enAchievements = {
    "a1_title": "Explorer",
    "a2_title": "Favorite Hunter",
    "a3_title": "Trip Planner",
    "a4_title": "Super Fan"
  };

  final arAchievements = {
    "a1_title": "المستكشف",
    "a2_title": "صائد المفضلات",
    "a3_title": "مخطط الرحلات",
    "a4_title": "المعجب الأكبر"
  };

  enData['gamification']['close'] = "Close";
  arData['gamification']['close'] = "إغلاق";
  enData['gamification']['unlocked'] = "Unlocked!";
  arData['gamification']['unlocked'] = "مفتوح!";
  enData['gamification']['achievementUnlockedDesc'] = "You've earned a new badge. Keep exploring to collect more!";
  arData['gamification']['achievementUnlockedDesc'] = "لقد حصلت على وسام جديد. استمر في الاستكشاف لجمع المزيد!";
  enData['gamification']['yourPoints'] = "My Points";
  arData['gamification']['yourPoints'] = "نقاطي";
  enData['gamification']['pts'] = "pts";
  arData['gamification']['pts'] = "نقطة";
  enData['gamification']['redeemBtn'] = "Redeem";
  arData['gamification']['redeemBtn'] = "استبدال";
  enData['gamification']['missionCompleted'] = "MISSION COMPLETED";
  arData['gamification']['missionCompleted'] = "المهمة اكتملت";
  enData['gamification']['newAchievement'] = "NEW ACHIEVEMENT";
  arData['gamification']['newAchievement'] = "إنجاز جديد";
  enData['gamification']['awesome'] = "AWESOME!";
  arData['gamification']['awesome'] = "مبروك!";

  enData['gamification']['missions'] = enMissions;
  enData['gamification']['rewards'] = enRewards;
  enData['gamification']['achievements'] = enAchievements;

  arData['gamification']['missions'] = arMissions;
  arData['gamification']['rewards'] = arRewards;
  arData['gamification']['achievements'] = arAchievements;

  enFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(enData));
  arFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(arData));
}
