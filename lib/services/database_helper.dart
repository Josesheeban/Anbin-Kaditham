import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _bibleDb, _userDatabase, _calendarDatabase, _dailySaintsDatabase, _saintDetailsDatabase;
  static const String TABLE_BOOKMARKS = "saved_verses";

  DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static DatabaseHelper get instance => _instance;

  // Metadata
  static const List<Map<String, dynamic>> catholicBooksMeta = [
    {"id": 1, "tamil": "தொடக்க நூல்", "english": "Genesis", "testament": "Old", "chapters": 50},
    {"id": 2, "tamil": "விடுதலைப் பயணம்", "english": "Exodus", "testament": "Old", "chapters": 40},
    {"id": 3, "tamil": "லேவியர்", "english": "Leviticus", "testament": "Old", "chapters": 27},
    {"id": 4, "tamil": "எண்ணிக்கை", "english": "Numbers", "testament": "Old", "chapters": 36},
    {"id": 5, "tamil": "இணைச் சட்டம்", "english": "Deuteronomy", "testament": "Old", "chapters": 34},
    {"id": 6, "tamil": "யோசுவா", "english": "Joshua", "testament": "Old", "chapters": 24},
    {"id": 7, "tamil": "நீதித் தலைவர்கள்", "english": "Judges", "testament": "Old", "chapters": 21},
    {"id": 8, "tamil": "ரூத்", "english": "Ruth", "testament": "Old", "chapters": 4},
    {"id": 9, "tamil": "1 சாமுவேல்", "english": "1 Samuel", "testament": "Old", "chapters": 31},
    {"id": 10, "tamil": "2 சாமுவேல்", "english": "2 Samuel", "testament": "Old", "chapters": 24},
    {"id": 11, "tamil": "1 அரசர்கள்", "english": "1 Kings", "testament": "Old", "chapters": 22},
    {"id": 12, "tamil": "2 அரசர்கள்", "english": "2 Kings", "testament": "Old", "chapters": 25},
    {"id": 13, "tamil": "1 குறிப்பேடு", "english": "1 Chronicles", "testament": "Old", "chapters": 29},
    {"id": 14, "tamil": "2 குறிப்பேடு", "english": "2 Chronicles", "testament": "Old", "chapters": 36},
    {"id": 15, "tamil": "எஸ்றா", "english": "Ezra", "testament": "Old", "chapters": 10},
    {"id": 16, "tamil": "நெகேமியா", "english": "Nehemiah", "testament": "Old", "chapters": 13},
    {"id": 17, "tamil": "தோபித்து", "english": "Tobit", "testament": "Old", "chapters": 14},
    {"id": 18, "tamil": "யூதித்து", "english": "Judith", "testament": "Old", "chapters": 16},
    {"id": 19, "tamil": "எஸ்தர்", "english": "Esther", "testament": "Old", "chapters": 16},
    {"id": 20, "tamil": "1 மக்கபேயர்", "english": "1 Maccabees", "testament": "Old", "chapters": 16},
    {"id": 21, "tamil": "2 மக்கபேயர்", "english": "2 Maccabees", "testament": "Old", "chapters": 15},
    {"id": 22, "tamil": "யோபு", "english": "Job", "testament": "Old", "chapters": 42},
    {"id": 23, "tamil": "திருப்பாடல்கள்", "english": "Psalms", "testament": "Old", "chapters": 150},
    {"id": 24, "tamil": "நீதிமொழிகள்", "english": "Proverbs", "testament": "Old", "chapters": 31},
    {"id": 25, "tamil": "சபை உரையாளர்", "english": "Ecclesiastes", "testament": "Old", "chapters": 12},
    {"id": 26, "tamil": "உன்னதப்பாட்டு", "english": "Song of Songs", "testament": "Old", "chapters": 8},
    {"id": 27, "tamil": "ஞானம்", "english": "Wisdom", "testament": "Old", "chapters": 19},
    {"id": 28, "tamil": "சீராக்", "english": "Sirach", "testament": "Old", "chapters": 51},
    {"id": 29, "tamil": "எசாயா", "english": "Isaiah", "testament": "Old", "chapters": 66},
    {"id": 30, "tamil": "எரேமியா", "english": "Jeremiah", "testament": "Old", "chapters": 52},
    {"id": 31, "tamil": "புலம்பல்", "english": "Lamentations", "testament": "Old", "chapters": 5},
    {"id": 32, "tamil": "பாரூக்கு", "english": "Baruch", "testament": "Old", "chapters": 6},
    {"id": 33, "tamil": "எசேக்கியேல்", "english": "Ezekiel", "testament": "Old", "chapters": 48},
    {"id": 34, "tamil": "தானியேல்", "english": "Daniel", "testament": "Old", "chapters": 14},
    {"id": 35, "tamil": "ஓசேயா", "english": "Hosea", "testament": "Old", "chapters": 14},
    {"id": 36, "tamil": "யோவேல்", "english": "Joel", "testament": "Old", "chapters": 3},
    {"id": 37, "tamil": "ஆமோஸ்", "english": "Amos", "testament": "Old", "chapters": 9},
    {"id": 38, "tamil": "ஒபதியா", "english": "Obadiah", "testament": "Old", "chapters": 1},
    {"id": 39, "tamil": "யோனா", "english": "Jonah", "testament": "Old", "chapters": 4},
    {"id": 40, "tamil": "மீக்கா", "english": "Micah", "testament": "Old", "chapters": 7},
    {"id": 41, "tamil": "நாக்கூம்", "english": "Nahum", "testament": "Old", "chapters": 3},
    {"id": 42, "tamil": "அபகூக்கு", "english": "Habakkuk", "testament": "Old", "chapters": 3},
    {"id": 43, "tamil": "செப்பனியா", "english": "Zephaniah", "testament": "Old", "chapters": 3},
    {"id": 44, "tamil": "ஆகாய்", "english": "Haggai", "testament": "Old", "chapters": 2},
    {"id": 45, "tamil": "செக்கரியா", "english": "Zechariah", "testament": "Old", "chapters": 14},
    {"id": 46, "tamil": "மலாக்கி", "english": "Malachi", "testament": "Old", "chapters": 4},
    {"id": 47, "tamil": "மத்தேயு", "english": "Matthew", "testament": "New", "chapters": 28},
    {"id": 48, "tamil": "மாற்கு", "english": "Mark", "testament": "New", "chapters": 16},
    {"id": 49, "tamil": "லூக்கா", "english": "Luke", "testament": "New", "chapters": 24},
    {"id": 50, "tamil": "யோவான்", "english": "John", "testament": "New", "chapters": 21},
    {"id": 51, "tamil": "திருத்தூதர் பணிகள்", "english": "Acts", "testament": "New", "chapters": 28},
    {"id": 52, "tamil": "உரோமையர்", "english": "Romans", "testament": "New", "chapters": 16},
    {"id": 53, "tamil": "1 கொரிந்தியர்", "english": "1 Corinthians", "testament": "New", "chapters": 16},
    {"id": 54, "tamil": "2 கொரிந்தியர்", "english": "2 Corinthians", "testament": "New", "chapters": 13},
    {"id": 55, "tamil": "கலாத்தியர்", "english": "Galatians", "testament": "New", "chapters": 6},
    {"id": 56, "tamil": "எபேசியர்", "english": "Ephesians", "testament": "New", "chapters": 6},
    {"id": 57, "tamil": "பிலிப்பியர்", "english": "Philippians", "testament": "New", "chapters": 4},
    {"id": 58, "tamil": "கொலோசியர்", "english": "Colossians", "testament": "New", "chapters": 4},
    {"id": 59, "tamil": "1 தெசலோனிக்கேயர்", "english": "1 Thessalonians", "testament": "New", "chapters": 5},
    {"id": 60, "tamil": "2 தெசலோனிக்கேயர்", "english": "2 Thessalonians", "testament": "New", "chapters": 3},
    {"id": 61, "tamil": "1 திமொத்தேயு", "english": "1 Timothy", "testament": "New", "chapters": 6},
    {"id": 62, "tamil": "2 திமொத்தேயு", "english": "2 Timothy", "testament": "New", "chapters": 4},
    {"id": 63, "tamil": "தீத்து", "english": "Titus", "testament": "New", "chapters": 3},
    {"id": 64, "tamil": "பிலேமோன்", "english": "Philemon", "testament": "New", "chapters": 1},
    {"id": 65, "tamil": "எபிரேயர்", "english": "Hebrews", "testament": "New", "chapters": 13},
    {"id": 66, "tamil": "யாக்கோபு", "english": "James", "testament": "New", "chapters": 5},
    {"id": 67, "tamil": "1 பேதுரு", "english": "1 Peter", "testament": "New", "chapters": 5},
    {"id": 68, "tamil": "2 பேதுரு", "english": "2 Peter", "testament": "New", "chapters": 3},
    {"id": 69, "tamil": "1 யோவான்", "english": "1 John", "testament": "New", "chapters": 5},
    {"id": 70, "tamil": "2 யோவான்", "english": "2 John", "testament": "New", "chapters": 1},
    {"id": 71, "tamil": "3 யோவான்", "english": "3 John", "testament": "New", "chapters": 1},
    {"id": 72, "tamil": "யூதா", "english": "Jude", "testament": "New", "chapters": 1},
    {"id": 73, "tamil": "திருவெளிப்பாடு", "english": "Revelation", "testament": "New", "chapters": 22}
  ];

  // Initializers
  Future<Database> get bibleDatabase async => _bibleDb ??= await _initAssetDatabase("bible_v2.db");
  Future<Database> get userDatabase async => _userDatabase ??= await _initUserDatabase();
  Future<Database> get calendarDatabase async => _calendarDatabase ??= await _initAssetDatabase("calendar.db");
  Future<Database> get dailySaintsDatabase async => _dailySaintsDatabase ??= await _initAssetDatabase("daily_saints.db");
  Future<Database> get saintDetailsDatabase async => _saintDetailsDatabase ??= await _initAssetDatabase("saint_details.db");

  Future<Database> _initAssetDatabase(String fileName) async {
    var path = join(await getDatabasesPath(), fileName);
    var file = File(path);
    if (!await file.exists()) {
      await Directory(dirname(path)).create(recursive: true);
      ByteData data = await rootBundle.load("assets/database/$fileName");
      await file.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
    }
    return await openDatabase(path);
  }

  Future<Database> _initUserDatabase() async {
    var path = join(await getDatabasesPath(), "user_data.db");
    return await openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute("CREATE TABLE IF NOT EXISTS $TABLE_BOOKMARKS (id INTEGER PRIMARY KEY, reference TEXT UNIQUE, title TEXT, verse_text TEXT, created_at TEXT)");
    });
  }

  // --- REQUIRED METHODS ---
  Future<List<Map<String, dynamic>>> getVerses(bool isTamil, int bookId, int chapter) async {
    return await (await bibleDatabase).rawQuery('SELECT * FROM verses WHERE book_id = ? AND chapter = ? ORDER BY verse_num ASC', [bookId, chapter]);
  }

  List<Map<String, dynamic>> getBooksMetadata(bool isTamil, String testament) {
    String type = testament.toLowerCase().contains("old") ? "Old" : "New";
    return catholicBooksMeta.where((b) => b["testament"] == type).map((b) => {
      "id": b["id"], "name": isTamil ? b["tamil"] : b["english"], "total_chapters": b["chapters"]
    }).toList();
  }

  // ✅ NEW METHOD: Added back for bookmark_screen.dart structural resolution
  Map<String, dynamic>? getBookMetaById(int id) {
    return catholicBooksMeta.firstWhere((element) => element["id"] == id, orElse: () => {});
  }

  Future<List<Map<String, dynamic>>> getBookmarks() async => await (await userDatabase).query(TABLE_BOOKMARKS, orderBy: "id DESC");
  
  Future<int> addBookmark(String ref, String title, String text) async => await (await userDatabase).insert(TABLE_BOOKMARKS, {'reference': ref, 'title': title, 'verse_text': text, 'created_at': DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.replace);
  
  Future<void> removeBookmark(String ref) async => await (await userDatabase).delete(TABLE_BOOKMARKS, where: 'reference = ?', whereArgs: [ref]);
  
  Future<bool> isBookmarked(String ref) async => (await (await userDatabase).query(TABLE_BOOKMARKS, where: 'reference = ?', whereArgs: [ref])).isNotEmpty;

  Future<Map<String, dynamic>?> getTodayContent() async => await getContentForDate(DateTime.now());
  
  Future<Map<String, dynamic>?> getContentForDate(DateTime date) async {
    String f = DateFormat('dd-MM-yyyy').format(date);
    return (await (await calendarDatabase).query('liturgical_calendar', where: 'date = ?', whereArgs: [f])).firstOrNull;
  }
}