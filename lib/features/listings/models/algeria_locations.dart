/// Algerian wilayas and communes used for listing filters and mock catalog data.
class AlgeriaLocation {
  const AlgeriaLocation({
    required this.code,
    required this.nameEn,
    required this.nameAr,
    required this.communes,
  });

  final String code;
  final String nameEn;
  final String nameAr;
  final List<AlgeriaCommune> communes;

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;
}

class AlgeriaCommune {
  const AlgeriaCommune({required this.nameEn, required this.nameAr});

  final String nameEn;
  final String nameAr;

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;
}

class AlgeriaLocations {
  AlgeriaLocations._();

  static const List<AlgeriaLocation> wilayas = [
    AlgeriaLocation(
      code: '16',
      nameEn: 'Algiers',
      nameAr: 'الجزائر',
      communes: [
        AlgeriaCommune(nameEn: 'Chéraga', nameAr: 'الشراقة'),
        AlgeriaCommune(nameEn: 'Hydra', nameAr: 'حيدرة'),
        AlgeriaCommune(nameEn: 'Bab Ezzouar', nameAr: 'باب الزوار'),
        AlgeriaCommune(nameEn: 'Ouled Fayet', nameAr: 'أولاد فايت'),
      ],
    ),
    AlgeriaLocation(
      code: '31',
      nameEn: 'Oran',
      nameAr: 'وهران',
      communes: [
        AlgeriaCommune(nameEn: 'Bir El Djir', nameAr: 'بئر الجير'),
        AlgeriaCommune(nameEn: 'Es Sénia', nameAr: 'السانية'),
        AlgeriaCommune(nameEn: 'Ain El Turk', nameAr: 'عين الترك'),
      ],
    ),
    AlgeriaLocation(
      code: '25',
      nameEn: 'Constantine',
      nameAr: 'قسنطينة',
      communes: [
        AlgeriaCommune(nameEn: 'El Khroub', nameAr: 'الخروب'),
        AlgeriaCommune(nameEn: 'Ali Mendjeli', nameAr: 'علي منجلي'),
        AlgeriaCommune(nameEn: 'Didouche Mourad', nameAr: 'ديدوش مراد'),
      ],
    ),
    AlgeriaLocation(
      code: '09',
      nameEn: 'Blida',
      nameAr: 'البليدة',
      communes: [
        AlgeriaCommune(nameEn: 'Boufarik', nameAr: 'بوفاريك'),
        AlgeriaCommune(nameEn: 'Ouled Yaïch', nameAr: 'أولاد يعيش'),
      ],
    ),
    AlgeriaLocation(
      code: '19',
      nameEn: 'Sétif',
      nameAr: 'سطيف',
      communes: [
        AlgeriaCommune(nameEn: 'El Eulma', nameAr: 'العلمة'),
        AlgeriaCommune(nameEn: 'Ain Arnat', nameAr: 'عين أرنات'),
      ],
    ),
    AlgeriaLocation(
      code: '23',
      nameEn: 'Annaba',
      nameAr: 'عنابة',
      communes: [
        AlgeriaCommune(nameEn: 'Sidi Amar', nameAr: 'سيدي عمار'),
        AlgeriaCommune(nameEn: 'El Bouni', nameAr: 'البوني'),
      ],
    ),
  ];

  static AlgeriaLocation? findByNameEn(String? nameEn) {
    if (nameEn == null) return null;
    for (final wilaya in wilayas) {
      if (wilaya.nameEn == nameEn) return wilaya;
    }
    return null;
  }
}
