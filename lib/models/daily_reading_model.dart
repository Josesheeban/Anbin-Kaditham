class DailyReading {
  final int id;
  final String date;
  final String color;
  final String season;
  final String feastTa;
  final String? firstReading;
  final String? psalm;          // Responsorial Psalm
  final String? secondReading;
  final String? alleluia;       // Gospel Acclamation
  final String? gospel;

  DailyReading({
    required this.id,
    required this.date,
    required this.color,
    required this.season,
    required this.feastTa,
    this.firstReading,
    this.psalm,
    this.secondReading,
    this.alleluia,
    this.gospel,
  });

  factory DailyReading.fromMap(Map<String, dynamic> json) {
    return DailyReading(
      id: json['id'] ?? 0,
      date: json['date'] ?? '',
      color: json['color'] ?? 'Green',
      season: json['season'] ?? '',
      feastTa: json['feast_ta'] ?? '',
      
      // 1. First Reading
      firstReading: json['first_reading'] ?? json['reading1'] ?? json['first_reading_ta'],
      
      // 2. Psalm (Pathilurai) - Checks ALL possible keys
      psalm: json['psalm'] ?? 
             json['psalm_ta'] ??           
             json['pathilurai'] ?? 
             json['pathilurai_paadal'] ?? 
             json['response'] ?? 
             json['responsorial_psalm'],
      
      // 3. Second Reading
      secondReading: json['second_reading'] ?? json['reading2'] ?? json['second_reading_ta'],
      
      // 4. Alleluia (Gospel Acclamation) - Checks ALL possible keys
      alleluia: json['alleluia'] ?? 
                json['alleluia_ta'] ??     
                json['acclamation'] ?? 
                json['acclamation_ta'] ??
                json['gospel_acclamation'] ?? 
                json['mun_isai'] ??
                json['narseithi_mun_vaaltholi'],
      
      // 5. Gospel
      gospel: json['gospel'] ?? json['gospel_ta'],
    );
  }

  // Helper for UI Colors
  String get colorHex {
    switch (color.toLowerCase()) {
      case 'red': return "0xFFFF0000";
      case 'green': return "0xFF008000";
      case 'violet': return "0xFFEE82EE";
      case 'gold': return "0xFFFFD700";
      case 'white': return "0xFFFFFFFF";
      case 'rose': return "0xFFFF007F";
      default: return "0xFF008000";
    }
  }
}