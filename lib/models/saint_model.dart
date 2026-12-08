class Saint {
  final int id;
  final String dateId;
  final String nameEn;
  final String nameTa;
  final String bioEn;
  final String bioTa;
  final String imageUrl;
  final String birth;
  final String death;
  final String causeOfDeathEn;
  final String causeOfDeathTa;
  final String miraclesEn;
  final String miraclesTa;
  final String feastDay;
  final String patronOf;

  Saint({
    required this.id,
    required this.dateId,
    required this.nameEn,
    required this.nameTa,
    required this.bioEn,
    required this.bioTa,
    required this.imageUrl,
    required this.birth,
    required this.death,
    required this.causeOfDeathEn,
    required this.causeOfDeathTa,
    required this.miraclesEn,
    required this.miraclesTa,
    required this.feastDay,
    required this.patronOf,
  });

  factory Saint.fromMap(Map<String, dynamic> map) {
    return Saint(
      id: map['id'] ?? 0,
      dateId: map['date_id'] ?? '',
      nameEn: map['name_en'] ?? '',
      nameTa: map['name_ta'] ?? '',
      bioEn: map['bio_en'] ?? '',
      bioTa: map['bio_ta'] ?? '',
      imageUrl: map['image_url'] ?? '',
      birth: map['birth'] ?? '',
      death: map['death'] ?? '',
      causeOfDeathEn: map['cause_of_death_en'] ?? '',
      causeOfDeathTa: map['cause_of_death_ta'] ?? '',
      miraclesEn: map['miracles_en'] ?? '',
      miraclesTa: map['miracles_ta'] ?? '',
      feastDay: map['feast_day'] ?? '',
      patronOf: map['patron_of'] ?? '',
    );
  }
}