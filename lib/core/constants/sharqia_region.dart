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

  String get translationKey => 'regions.$name';

  String get altTranslationKey => 'regions.${name}Alt';
}
