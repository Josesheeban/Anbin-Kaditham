import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class DailyVerseHelper {
  // 1. Singleton Pattern (Ensures we only load the file once)
  static final DailyVerseHelper _instance = DailyVerseHelper._internal();
  factory DailyVerseHelper() => _instance;
  DailyVerseHelper._internal();

  List<dynamic> _allVerses = [];

  // 2. Load JSON from Assets into Memory
  Future<void> loadVerses() async {
    // If already loaded, don't do it again
    if (_allVerses.isNotEmpty) return;

    try {
      // ✅ Make sure this filename matches what you put in pubspec.yaml
      String jsonString = await rootBundle.loadString('assets/json/daily_verses_catholic.json');
      _allVerses = json.decode(jsonString);
      print("✅ Loaded ${_allVerses.length} verses.");
    } catch (e) {
      print("❌ Error loading verses: $e");
    }
  }

  // 3. Get the Verse for Today
  Future<Map<String, dynamic>?> getTodayVerse() async {
    // Ensure data is loaded
    await loadVerses();
    
    // Get today's date in "MM-dd" format (e.g., "02-08") to match your JSON keys
    String todayId = DateFormat('MM-dd').format(DateTime.now());

    try {
      // Find the entry with the matching date_id
      var verse = _allVerses.firstWhere(
        (element) => element['date_id'] == todayId,
        orElse: () => null,
      );
      
      return verse;
    } catch (e) {
      print("❌ Error finding today's verse: $e");
      return null;
    }
  }
}