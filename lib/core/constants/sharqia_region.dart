enum SharqiaRegion {
  dammam,
  khobar,
  dhahran,
  ahsa,
  jubail,
  qatif,
  hafar,
  rasTanura,
  khafji;

  String get displayName {
    switch (this) {
      case SharqiaRegion.dammam:
        return 'Dammam';
      case SharqiaRegion.khobar:
        return 'Al Khobar';
      case SharqiaRegion.dhahran:
        return 'Dhahran';
      case SharqiaRegion.ahsa:
        return 'Al-Ahsa';
      case SharqiaRegion.jubail:
        return 'Jubail';
      case SharqiaRegion.qatif:
        return 'Qatif';
      case SharqiaRegion.hafar:
        return 'Hafar Al-Batin';
      case SharqiaRegion.rasTanura:
        return 'Ras Tanura';
      case SharqiaRegion.khafji:
        return 'Al-Khafji';
    }
  }

  String get displayNameAr {
    switch (this) {
      case SharqiaRegion.dammam:
        return 'الدمام';
      case SharqiaRegion.khobar:
        return 'الخبر';
      case SharqiaRegion.dhahran:
        return 'الظهران';
      case SharqiaRegion.ahsa:
        return 'الأحساء';
      case SharqiaRegion.jubail:
        return 'الجبيل';
      case SharqiaRegion.qatif:
        return 'القطيف';
      case SharqiaRegion.hafar:
        return 'حفر الباطن';
      case SharqiaRegion.rasTanura:
        return 'رأس تنورة';
      case SharqiaRegion.khafji:
        return 'الخفجي';
    }
  }
}
