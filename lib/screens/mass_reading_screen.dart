import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../services/database_helper.dart';

class MassReadingScreen extends StatefulWidget {
  final bool isTamil;
  final Map<String, dynamic>? dailyData;
  final int initialTabIndex;

  const MassReadingScreen({
    super.key, 
    required this.isTamil, 
    this.dailyData,
    this.initialTabIndex = 0
  });

  @override
  State<MassReadingScreen> createState() => _MassReadingScreenState();
}

class _MassReadingScreenState extends State<MassReadingScreen> with TickerProviderStateMixin {
  TabController? _tabController; 
  List<Map<String, String>> _tabs = [];
  Map<String, List<String>> _readingContent = {}; 
  
  bool _isLoading = true;
  Color _themeColor = Colors.green;
  
  late DateTime _selectedDate;
  Map<String, dynamic>? _currentData;

  @override
  void initState() {
    super.initState();
    if (widget.dailyData != null) {
      _currentData = widget.dailyData;
      try {
        _selectedDate = DateFormat('dd-MM-yyyy').parse(widget.dailyData!['date']);
      } catch (e) {
        _selectedDate = DateTime.now();
      }
    } else {
      _selectedDate = DateTime.now();
      _loadReadingsForDate(_selectedDate); 
    }

    if (_currentData != null) {
      _processDataAndBuildTabs();
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _loadReadingsForDate(DateTime date) async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getContentForDate(date);
    if (mounted) {
      setState(() {
        _selectedDate = date;
        _currentData = data;
      });
      _processDataAndBuildTabs();
    }
  }

  void _processDataAndBuildTabs() {
    _tabController?.dispose();

    if (_currentData == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    var data = _currentData!;
    String colorName = data['color'] ?? 'green';
    _themeColor = _parseColor(colorName);

    String? r1 = widget.isTamil ? (data['reading1'] ?? data['first_reading']) : (data['first_reading_en'] ?? data['reading1'] ?? data['first_reading']);
    String? ps = widget.isTamil ? (data['psalm'] ?? data['psalm_ta']) : (data['psalm_en'] ?? data['psalm'] ?? data['psalm_ta']);
    String? r2 = widget.isTamil ? (data['reading2'] ?? data['second_reading']) : (data['second_reading_en'] ?? data['reading2'] ?? data['second_reading']);
    String? al = widget.isTamil ? (data['alleluia'] ?? data['alleluia_ta']) : (data['alleluia_en'] ?? data['alleluia'] ?? data['alleluia_ta']);
    String? go = widget.isTamil ? (data['gospel']) : (data['gospel_en'] ?? data['gospel']);

    List<Map<String, String>> newTabs = [];
    if (r1 != null && r1.toString().length > 2) {
      newTabs.add({'title': widget.isTamil ? "முதல் வாசகம்" : "1st Reading", 'ref': r1, 'type': 'reading'});
    }
    if (ps != null && ps.toString().length > 2) {
      newTabs.add({'title': widget.isTamil ? "பதிலுரை" : "Psalm", 'ref': ps, 'type': 'psalm'});
    }
    if (r2 != null && r2.toString().length > 2) {
      newTabs.add({'title': widget.isTamil ? "2-ம் வாசகம்" : "2nd Reading", 'ref': r2, 'type': 'reading'});
    }
    if (al != null && al.toString().length > 2) {
      newTabs.add({'title': widget.isTamil ? "வாழ்த்தொலி" : "Acclamation", 'ref': al, 'type': 'alleluia'});
    }
    if (go != null && go.toString().length > 2) {
      newTabs.add({'title': widget.isTamil ? "நற்செய்தி" : "Gospel", 'ref': go, 'type': 'gospel'});
    }

    int safeIndex = 0;
    if (_tabs.isEmpty) safeIndex = widget.initialTabIndex;
    if (safeIndex >= newTabs.length) safeIndex = 0;

    _tabController = TabController(length: newTabs.length, vsync: this, initialIndex: safeIndex);

    if (mounted) setState(() => _tabs = newTabs);
    _fetchAllTexts(); 
  }

  int? _findBookIdFromTranslatedName(String name) {
    String clean = name.toLowerCase().trim();
    Map<String, int> bookIdMap = {
      "genesis": 1, "exodus": 2, "leviticus": 3, "numbers": 4, "deuteronomy": 5,
      "joshua": 6, "judges": 7, "ruth": 8, "1 samuel": 9, "2 samuel": 10,
      "1 kings": 11, "2 kings": 12, "1 chronicles": 13, "2 chronicles": 14,
      "ezra": 15, "nehemiah": 16, "tobit": 17, "judith": 18, "esther": 19,
      "1 maccabees": 20, "2 maccabees": 21, "job": 22, "psalm": 23, "proverbs": 24,
      "ecclesiastes": 25, "song": 26, "wisdom": 27, "sirach": 28, "isaiah": 29,
      "jeremiah": 30, "lamentations": 31, "baruch": 32, "ezekiel": 33, "daniel": 34,
      "hosea": 35, "joel": 36, "amos": 37, "obadiah": 38, "jonah": 39, "micah": 40,
      "nahum": 41, "habakkuk": 42, "zephaniah": 43, "haggai": 44, "zechariah": 45,
      "malachi": 46, "matthew": 47, "mark": 48, "luke": 49, "john": 50, "acts": 51,
      "romans": 52, "1 corinthians": 53, "2 corinthians": 54, "galatians": 55,
      "ephesians": 56, "philippians": 57, "colossians": 58, "1 thessalonians": 59,
      "2 thessalonians": 60, "1 timothy": 61, "2 timothy": 62, "titus": 63,
      "philemon": 64, "hebrews": 65, "james": 66, "1 peter": 67, "2 peter": 68,
      "1 john": 69, "2 john": 70, "3 john": 71, "jude": 72, "revelation": 73
    };
    return bookIdMap[clean];
  }

  String _translateToEnglish(String ref) {
    if (ref.isEmpty) return ref;
    
    Map<String, String> textMap = {
      "அல்லேலூயா, அல்லேலூயா!": "Alleluia, Alleluia!",
      "இறை வார்த்தையே கடவுளின் வித்து": "The seed is the word of God",
      "எங்கள் அரசே, உமக்கு வணக்கம்": "Hail to our King",
      "மரியா சிலுவையடியில் நின்றார்": "Mary stood by the cross",
      "தூய ஆவியே எழுந்தருளி வாரும்!": "Come, Holy Spirit!",
      "மரியா விண்ணேற்பு அடைந்தார்; வானதூதர்கள் அக்களிக்கின்றார்கள்": "Mary is assumed into heaven; the angels rejoice",
      "விதை இறைவனின் வார்த்தை; விதைப்பவர் கிறிஸ்துவே;": "The seed is the word of God, Christ is the sower",
      "அன்னை மரியா பேறுபெற்றவர்; தகுதியோடு அவர் ஆண்டவரைச் சுமந்தார்.": "Blessed is the Virgin Mary, who bore the Lord",
      "இறைவா, உம்மை போற்றுகின்றோம்;": "We praise you, O God",
      "புнить நாள் ஒன்று!": "A holy day has dawned!",
      "எளியோருக்கு நற்செய்தி அறிவிக்க": "To bring glad tidings to the poor"
    };

    if (textMap.containsKey(ref.trim())) return textMap[ref.trim()]!;

    Map<String, String> bookMap = {
      "1 யோவா": "1 John", "2 யோவா": "2 John", "3 யோவா": "3 John", "யோவா": "John",
      "1 பேது": "1 Peter", "2 பேது": "2 Peter", "பேது": "1 Peter",
      "1 தெச": "1 Thessalonians", "2 தெச": "2 Thessalonians", "தெச": "1 Thessalonians",
      "1 திமொ": "1 Timothy", "2 திமொ": "2 Timothy", "திமொ": "1 Timothy",
      "1 கொரி": "1 Corinthians", "2 கொரி": "2 Corinthians", "கொரி": "1 Corinthians",
      "1 மக்க": "1 Maccabees", "2 மக்க": "2 Maccabees", "1 மக்": "1 Maccabees", "2 மக்": "2 Maccabees", "மக்க": "1 Maccabees", "மக்": "1 Maccabees",
      "1 சாமு": "1 Samuel", "2 சாமு": "2 Samuel", "சாமு": "1 Samuel",
      "1 அர": "1 Kings", "2 அர": "2 Kings", "அர": "1 Kings", "அரசர்கள்": "1 Kings",
      "1 குறி": "1 Chronicles", "2 குறி": "2 Chronicles", "குறி": "1 Chronicles",
      "தொநூ": "Genesis", "தொடக்க நூல்": "Genesis", "தொடக்க": "Genesis",
      "விப": "Exodus", "விடுதலைப் பயணம்": "Exodus", "விடுதலை": "Exodus",
      "லேவி": "Leviticus", "லேவியர்": "Leviticus",
      "எண்": "Numbers", "எண்ணிக்கை": "Numbers",
      "இச": "Deuteronomy", "இணைச் சட்டம்": "Deuteronomy", "இணைச்": "Deuteronomy", "இணைச்சட்டம்": "Deuteronomy",
      "யோசு": "Joshua", "யோசுவா": "Joshua",
      "நீதித": "Judges", "நீதித்த": "Judges", "நீதித் தலைவர்கள்": "Judges",
      "ரூத்": "Ruth",
      "எஸ்ரா": "Ezra", "எஸ்றா": "Ezra", "எஸ்": "Ezra",
      "நெகே": "Nehemiah", "நெகேமியா": "Nehemiah",
      "தோபி": "Tobit", "தோபித்து": "Tobit",
      "யூதி": "Judith", "யூதித்து": "Judith",
      "எஸ்த": "Esther", "எஸ்தர்": "Esther",
      "யோபு": "Job",
      "திபா": "Psalm", "சங்": "Psalm", "திருப்பாடல்கள்": "Psalm", "திருப்பா": "Psalm",
      "நீதிம": "Proverbs", "நீதிமொழிகள்": "Proverbs", "நீதி": "Proverbs",
      "சஉ": "Ecclesiastes", "சபை உரையாளர்": "Ecclesiastes", "சபை": "Ecclesiastes",
      "இபா": "Song", "உன்னதப்பாட்டு": "Song", "இனிமை": "Song", "இனி": "Song",
      "சாஞா": "Wisdom", "ஞானம்": "Wisdom", "ஞா": "Wisdom", "ஞான": "Wisdom", "சால": "Wisdom",
      "சீர்": "Sirach", "சீரா": "Sirach", "சீராக்": "Sirach",
      "எசா": "Isaiah", "எசாயா": "Isaiah", "ஏசா": "Isaiah",
      "எரே": "Jeremiah", "எரேமியா": "Jeremiah",
      "புல": "Lamentations", "புலம்பல்": "Lamentations",
      "பாரூ": "Baruch", "பாரூக்கு": "Baruch",
      "எசேக்": "Ezekiel", "எசேக்கியேல்": "Ezekiel", "எசே": "Ezekiel",
      "தானி": "Daniel", "தானியேல்": "Daniel",
      "ஓசி": "Hosea", "ஓசேயா": "Hosea",
      "யோவே": "Joel", "யோவேல்": "Joel",
      "ஆமோ": "Amos", "ஆமோஸ்": "Amos",
      "ஒப": "Obadiah", "ஒபதியா": "Obadiah",
      "யோனா": "Jonah",
      "மீக்": "Micah", "மீக்கா": "Micah",
      "நாகூ": "Nahum", "நகூம்": "Nahum", "நாக்கூம்": "Nahum",
      "அபக்": "Habakkuk", "அபா": "Habakkuk", "அப": "Habakkuk", "அபகூக்கு": "Habakkuk",
      "செப்": "Zephaniah", "செப்பனியா": "Zephaniah",
      "ஆகா": "Haggai", "ஆகாய்": "Haggai",
      "சக்க": "Zechariah", "செக்": "Zechariah", "செக்கரியா": "Zechariah",
      "மலா": "Malachi", "மலாக்கி": "Malachi",
      "மத்": "Matthew", "மத்தேயு": "Matthew",
      "மாற்": "Mark", "மாற்கு": "Mark",
      "லூக்": "Luke", "லூக்கா": "Luke", 
      "பில": "Philemon", "பிலேமோன்": "Philemon", 
      "திப": "Acts", "திருத்தூதர்": "Acts", "திருத்தூதர் பணிகள்": "Acts",
      "உரோ": "Romans", "உரோமையர்": "Romans",
      "கலா": "Galatians", "கலாத்தியர்": "Galatians",
      "எபே": "Ephesians", "எபேசியர்": "Ephesians",
      "பிலி": "Philippians", "பிலிப்பியர்": "Philippians",
      "கொலோ": "Colossians", "கொலோசியர்": "Colossians",
      "தீத்": "Titus", "தீத்து": "Titus",
      "எபி": "Hebrews", "எபிரேயர்": "Hebrews",
      "யாக்": "James", "யாக்கோபு": "James",
      "யூதா": "Jude",
      "திவெ": "Revelation", "திருவெளிப்பாடு": "Revelation", "திருவெ": "Revelation", "வெளி": "Revelation"
    };

    var keys = bookMap.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    
    for (var key in keys) {
      if (ref.startsWith(key)) {
        return ref.replaceFirst(key, bookMap[key]!);
      }
    }
    return ref;
  }

  String _cleanVerseText(String text) {
    if (!widget.isTamil) return text; 
    
    String cleaned = text.replaceAll(RegExp(r'[a-zA-Z]'), '');
    cleaned = cleaned
        .replaceAll(RegExp(r'[()\[\]{}<>]'), '')
        .replaceAll(RegExp(r'''[\u2018\u2019\u201C\u201D"\'\\]'''), '');

    cleaned = cleaned.replaceAll(RegExp(r'''[^\u0B80-\u0BFF0-9\s.,!?:;"'-]'''), '');

    return cleaned
        .replaceAll(RegExp(r'\s+;'), ';')
        .replaceAll(RegExp(r'\s+:'), ':')
        .replaceAll(RegExp(r'\s+\.'), '.')
        .replaceAll(RegExp(r'\s+,'), ',')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> _fetchAllTexts() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    Map<String, List<String>> newContent = {};

    for (var tab in _tabs) {
      String originalRef = tab['ref']!;
      String cleanRef = originalRef.split('\n').first.trim()
          .replaceAll(RegExp(r'\s*:\s*'), ':')
          .replaceAll(RegExp(r'\s*-\s*'), '-');
      
      String englishTranslatedRef = _translateToEnglish(cleanRef);
      
      // ✅ SMART REGEX: Handles standard "Book Chapter:Verses" AND single-chapter books written without a chapter prefix (e.g., "Philemon 9-10")
      RegExp regExpWithChapter = RegExp(r'([1-3]?\s?[^\d:]+)\s+(\d+):([\d\-,a-zA-Z\s]+)');
      RegExp regExpSingleChapter = RegExp(r'([1-3]?\s?Philemon|Jude|2 John|3 John)\s+([\d\-,a-zA-Z\s]+)', caseSensitive: false);
      
      var match = regExpWithChapter.firstMatch(englishTranslatedRef);
      
      String bookName = "";
      int chapter = 1;
      String verseGroup = "";

      if (match != null) {
        bookName = match.group(1)!.trim();
        chapter = int.parse(match.group(2)!.trim());
        verseGroup = match.group(3)!.trim();
      } else {
        // Fallback check for single-chapter books formatted like "Philemon 9-10"
        var singleMatch = regExpSingleChapter.firstMatch(englishTranslatedRef);
        if (singleMatch != null) {
          bookName = singleMatch.group(1)!.trim();
          chapter = 1; // Default to Chapter 1 for single-chapter books
          verseGroup = singleMatch.group(2)!.trim();
        }
      }

      if (bookName.isNotEmpty && verseGroup.isNotEmpty) {
        List<int> targetVerses = _parseVerseSelection(verseGroup);
        int? bookId = _findBookIdFromTranslatedName(bookName);

        if (bookId != null && targetVerses.isNotEmpty) {
          final rawVerses = await DatabaseHelper.instance.getVerses(widget.isTamil, bookId, chapter);
          List<String> textLines = [];

          for (var row in rawVerses) {
            int vNum = (row["verse_num"] ?? row["verse"] ?? row["v"] ?? 0) as int;
            
            String text = widget.isTamil 
                ? (row["tamil_text"] ?? row["tamil"] ?? row["content"] ?? "").toString()
                : (row["english_text"] ?? row["english"] ?? row["content"] ?? "").toString();
            
            if (targetVerses.contains(vNum)) {
              String finalOutput = widget.isTamil ? _cleanVerseText(text) : text;
              textLines.add("$vNum. $finalOutput");
            }
          }
          newContent[originalRef] = textLines.isNotEmpty ? textLines : [cleanRef];
        } else {
          newContent[originalRef] = [cleanRef];
        }
      } else {
        newContent[originalRef] = [cleanRef];
      }
    }
    
    if (mounted) {
      setState(() { 
        _readingContent = newContent; 
        _isLoading = false; 
      });
    }
  }

  List<int> _parseVerseSelection(String selection) {
    List<int> verses = [];
    String cleaned = selection.replaceAll(RegExp(r'[a-zA-Z\s]'), '');
    
    List<String> parts = cleaned.split(',');
    for (String part in parts) {
      if (part.contains('-')) {
        List<String> range = part.split('-');
        if (range.length == 2) {
          int start = int.tryParse(range[0]) ?? 0;
          int end = int.tryParse(range[1]) ?? 0;
          if (start > 0 && end >= start) {
            for (int i = start; i <= end; i++) {
              verses.add(i);
            }
          }
        }
      } else {
        int v = int.tryParse(part) ?? 0;
        if (v > 0) verses.add(v);
      }
    }
    return verses;
  }

  void _changeDate(int days) {
    _loadReadingsForDate(_selectedDate.add(Duration(days: days)));
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: _themeColor)),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) _loadReadingsForDate(picked);
  }

  Color _parseColor(String? name) {
    if (name == null) return const Color(0xFF1F3C88);
    switch (name.toLowerCase().trim()) {
      case 'red': return Colors.red.shade900;
      case 'white': return const Color(0xFFE0E0E0);
      case 'gold': return const Color(0xFFD4AF37);
      case 'green': return Colors.green.shade800;
      case 'purple': case 'violet': return Colors.purple.shade800;
      case 'rose': return Colors.pinkAccent;
      default: return const Color(0xFF1F3C88);
    }
  }

  Color _getTextColorForBg(Color bg) {
    return (bg.computeLuminance() > 0.5) ? Colors.black : Colors.white;
  }

  String _getTranslatedSeason(String? rawSeason, bool isTamil) {
    if (rawSeason == null) return "";
    if (!isTamil) return rawSeason;
    String lower = rawSeason.toLowerCase();
    if (lower.contains("ordinary")) return "பொதுக்காலம்";
    if (lower.contains("lent")) return "தவக்காலம்";
    if (lower.contains("advent")) return "திருவருகைக் காலம்";
    if (lower.contains("christmas")) return "கிறிஸ்து பிறப்பு காலம்";
    if (lower.contains("easter")) return "உயிர்ப்பு காலம்";
    return rawSeason;
  }

  @override
  Widget build(BuildContext context) {
    Color textColor = _getTextColorForBg(_themeColor);
    String dateDisplay = DateFormat('EEEE, d MMMM yyyy').format(_selectedDate);
    
    String seasonDisplay = _getTranslatedSeason(_currentData?['season'], widget.isTamil);
    String feast = "";
    
    if (_currentData != null) {
      if (widget.isTamil) {
        feast = _currentData!['feast_ta']?.toString() ?? _currentData!['feast']?.toString() ?? "";
      } else {
        String feastEn = _currentData!['feast_en']?.toString() ?? "";
        feast = feastEn.isNotEmpty ? feastEn : (_currentData!['feast']?.toString() ?? "");
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: _themeColor,
        iconTheme: IconThemeData(color: textColor),
        title: Text(widget.isTamil ? "திருப்பலி வாசகங்கள்" : "Mass Readings", style: GoogleFonts.hindMadurai(color: textColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: _shareCurrentReading),
          IconButton(icon: const Icon(Icons.calendar_today), onPressed: _pickDate),
        ],
        bottom: _tabs.isEmpty || _tabController == null ? null : TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: textColor,
          unselectedLabelColor: textColor.withValues(alpha: 0.6),
          indicatorColor: textColor,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: _tabs.map((t) => Tab(text: t['title'])).toList(),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _tabs.isEmpty 
            ? Center(child: Text("No readings found for this date", style: GoogleFonts.hindMadurai(fontSize: 16)))
            : TabBarView(
                key: ValueKey(_tabs.length.toString() + _selectedDate.toString()), 
                controller: _tabController,
                children: _tabs.map((tab) => _buildReadingPage(tab, dateDisplay, seasonDisplay, feast)).toList(),
              ),
    );
  }

  Widget _buildReadingPage(Map<String, String> tabData, String dateStr, String season, String feast) {
    String ref = tabData['ref']!;
    List<String>? content = _readingContent[ref];
    bool isGospel = tabData['type'] == 'gospel';

    String displayRef = ref.split('\n').first.trim();
    if (!widget.isTamil) {
      displayRef = _translateToEnglish(displayRef);
    } else {
      displayRef = _cleanVerseText(displayRef);
    }
    
    bool hasNoContent = false;
    if (content == null || content.isEmpty) {
        hasNoContent = true;
    } else if (content.length == 1 && content.first == displayRef) {
        if (RegExp(r'\d+:\d+').hasMatch(displayRef)) {
            hasNoContent = true;
        }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(icon: const Icon(Icons.chevron_left, color: Colors.grey, size: 30), onPressed: () => _changeDate(-1)),
              GestureDetector(
                onTap: _pickDate, 
                child: Text(dateStr, style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.orange.shade800))
              ),
              IconButton(icon: const Icon(Icons.chevron_right, color: Colors.grey, size: 30), onPressed: () => _changeDate(1)),
            ],
          ),
          const SizedBox(height: 15),
          
          if (season.isNotEmpty || feast.isNotEmpty)
            Container(
              width: double.infinity, padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFFF3E0), border: Border(left: BorderSide(color: _themeColor, width: 4)), borderRadius: BorderRadius.circular(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (season.isNotEmpty)
                    Text(season, style: GoogleFonts.hindMadurai(color: _themeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                  if (season.isNotEmpty && feast.isNotEmpty) 
                    const SizedBox(height: 4),
                  if (feast.isNotEmpty)
                    Text(feast, style: GoogleFonts.hindMadurai(color: Colors.brown.shade800, fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
            
          const SizedBox(height: 20),
          Text(tabData['title']!.replaceAll('\n', ' '), style: GoogleFonts.hindMadurai(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown.shade900)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(20)),
            child: Text(displayRef, style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, fontSize: 14, fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 20),
          
          if (hasNoContent)
              Padding(
                padding: const EdgeInsets.only(top: 20.0), 
                child: Text(widget.isTamil 
                    ? "மன்னிக்கவும், இந்த வாசகத்தை ஏற்றுவதில் பிழை.\n(DB Reference: $displayRef)" 
                    : "Verse not found in Database.\n(Reference: $displayRef)", 
                style: GoogleFonts.hindMadurai(fontSize: 16, color: Colors.grey))
              )
          else
            ...content!.map((line) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0), 
              child: Text(
                line, 
                style: GoogleFonts.hindMadurai(fontSize: 18, height: 1.6, color: isGospel ? Colors.red.shade900 : Colors.black87)
              )
            )),
            
          const SizedBox(height: 40),
          Center(child: Text(isGospel ? (widget.isTamil ? "கிறிஸ்துவின் நற்செய்தி" : "The Gospel of the Lord") : (widget.isTamil ? "ஆண்டவரின் அருள்வாக்கு" : "The Word of the Lord"), style: GoogleFonts.hindMadurai(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey))),
          Center(child: Text(isGospel ? (widget.isTamil ? "கிறிஸ்துவே உமக்கு புகழ்" : "Praise to you, Lord Jesus Christ") : (widget.isTamil ? "இறைவா உமக்கு நன்றி" : "Thanks be to God"), style: GoogleFonts.hindMadurai(fontSize: 12, color: Colors.grey))),
        ],
      ),
    );
  }

  void _shareCurrentReading() {
    if (_tabController == null) return;
    int index = _tabController!.index;
    if (index < 0 || index >= _tabs.length) return;
    var tab = _tabs[index];
    String ref = tab['ref']!;
    List<String>? content = _readingContent[ref];
    String text = content?.join("\n") ?? ref;
    Share.share("${tab['title']} ($ref)\n\n$text");
  }
}