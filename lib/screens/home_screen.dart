import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../theme_manager.dart'; 
import '../language_manager.dart';
import '../services/database_helper.dart' as db; 
import '../services/saint_database_helper.dart'; 
import '../services/daily_verse_helper.dart';     
import '../services/liturgical_theme_service.dart'; 
import '../services/notification_service.dart';
import '../models/saint_model.dart';            

import 'about_us_screen.dart'; 
import 'mass_reading_screen.dart';
import 'bookmark_screen.dart';
import 'saints_main_screen.dart'; 
import 'prayer_list_screen.dart'; 
import 'vatican_news_screen.dart';
import 'rosary_screen.dart'; 
import 'prayer_journal_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isTamil;
  final Function(int) onTabChange;
  final Map<String, dynamic>? dailyData; 

  const HomeScreen({
    super.key,
    required this.isTamil, 
    required this.onTabChange,
    this.dailyData,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final Color gold = const Color(0xFFD4AF37);
  
  Map<String, dynamic>? _currentData;
  DateTime _selectedDate = DateTime.now();
  
  bool _isLoading = true; 

  late Future<Saint?> _dailySaintFuture;
  late Future _dailyVerseFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    if (widget.dailyData != null && widget.dailyData!['date'] != null) {
      try {
        _selectedDate = DateFormat('dd-MM-yyyy').parse(widget.dailyData!['date']);
      } catch (e) {
        _selectedDate = DateTime.now();
      }
    }
    
    _initAppAndLoadData();
  }

  Future<void> _initAppAndLoadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      try {
        await Future.wait([
          SaintDatabaseHelper.instance.database.timeout(const Duration(seconds: 3)),
          DailyVerseHelper().loadVerses().timeout(const Duration(seconds: 2)),
        ]);
      } catch (e) {
        print("⚠️ Offline DB Init Warning: $e");
      }

      String todayId = DateFormat('MM-dd').format(_selectedDate);
      _dailySaintFuture = SaintDatabaseHelper.instance.getSaintByDate(todayId);
      _dailyVerseFuture = DailyVerseHelper().getTodayVerse();

      await _fetchReadingsForDate(_selectedDate);

    } catch (e) {
      print("❌ Critical App Error: $e");
      _setSafeDefaultData(_selectedDate);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _fetchReadingsForDate(_selectedDate);
    }
  }

  String getValidImageUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    String cleanUrl = url.trim();
    if (cleanUrl.contains("upload.wikimedia.org") && cleanUrl.contains("/thumb/")) {
      cleanUrl = cleanUrl.replaceAll("/thumb/", "/");
      int lastSlash = cleanUrl.lastIndexOf("/");
      if (lastSlash != -1) cleanUrl = cleanUrl.substring(0, lastSlash);
    }
    if (!cleanUrl.contains("%")) return Uri.encodeFull(cleanUrl);
    return cleanUrl;
  }

  Future<void> _pickDate() async {
    Color themeColor = LiturgicalThemeService.instance.parseLiturgicalColor(_currentData?['color']);
    
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: themeColor),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _selectedDate) {
      LiturgicalThemeService.instance.updateLiturgicalColor(picked);

      setState(() {
        _selectedDate = picked;
        _isLoading = true; 
        String todayId = DateFormat('MM-dd').format(picked);
        _dailySaintFuture = SaintDatabaseHelper.instance.getSaintByDate(todayId);
      });
      
      await _fetchReadingsForDate(picked);
      
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchReadingsForDate(DateTime date) async {
    try {
      var localData = await db.DatabaseHelper.instance.getContentForDate(date);
      
      if (localData != null && mounted) {
        LiturgicalThemeService.instance.setLiturgicalColor(localData['color']?.toString());
        setState(() {
          _currentData = {
            'date': localData['date'],
            'color': localData['color'],
            'season': localData['season'],
            'feast_ta': localData['feast_ta'],
            'feast_en': localData['feast_en'],
            
            'reading1': widget.isTamil ? localData['first_reading'] : (localData['first_reading_en'] ?? localData['first_reading']),
            'reading2': widget.isTamil ? localData['second_reading'] : (localData['second_reading_en'] ?? localData['second_reading']),
            'psalm': widget.isTamil ? localData['psalm'] : (localData['psalm_en'] ?? localData['psalm']),
            'alleluia': widget.isTamil ? localData['alleluia'] : (localData['alleluia_en'] ?? localData['alleluia']),
            'gospel': widget.isTamil ? localData['gospel'] : (localData['gospel_en'] ?? localData['gospel']),
          };
        });
      } else {
        _setSafeDefaultData(date);
      }
    } catch (e) {
      _setSafeDefaultData(date);
    }
  }

  void _setSafeDefaultData(DateTime date) {
    if (!mounted) return;
    LiturgicalThemeService.instance.setLiturgicalColor('green');
    setState(() {
      _currentData = {
        'date': DateFormat('dd-MM-yyyy').format(date),
        'color': 'green',
        'season': 'Ordinary Time',
        'feast_ta': '',
      };
    });
  }

  Color _getTextColorFor(String? colorName) {
    if (colorName == null) return Colors.white;
    String code = colorName.toLowerCase().trim();
    if (code == 'gold' || code == 'white') return Colors.black;
    return Colors.white;
  }

  String _getTranslatedColorName(String? colorName) {
    if (colorName == null) return "";
    String code = colorName.toLowerCase().trim();
    if (widget.isTamil) {
      if (code == "gold") return "பொன் நிறம்"; 
      if (code == "white") return "வெள்ளை";   
      if (code == "green") return "பச்சை";     
      if (code == "red") return "சிவப்பு";     
      if (code == "purple") return "ஊதா";      
      if (code == "rose") return "ரோஸ்";       
    } else {
      if (code.isNotEmpty) return "${code[0].toUpperCase()}${code.substring(1)}";
    }
    return colorName;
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
    String currentColorName = _currentData?['color'] ?? 'green';
    
    Color mainColor = LiturgicalThemeService.instance.parseLiturgicalColor(currentColorName);
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA);
    Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = isDark ? Colors.white : Colors.black;
    Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: CircularProgressIndicator(color: mainColor),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgColor, 
      
      // DRAWER
      drawer: Drawer(
        backgroundColor: cardColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: mainColor),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.church, size: 50, color: gold),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.isTamil ? "அன்பின் கடிதம்" : "Anbin Kaditham",
                      style: GoogleFonts.hindMadurai(color: _getTextColorFor(currentColorName), fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            
            ListTile(
              leading: Icon(Icons.newspaper, color: mainColor),
              title: Text(widget.isTamil ? "வத்திக்கான் செய்திகள்" : "Vatican News", style: TextStyle(color: textColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => VaticanNewsScreen(liturgicalColor: mainColor)));
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),
            
            ListTile(
              leading: Icon(Icons.church_outlined, color: mainColor),
              title: Text(widget.isTamil ? "நவநாள் ஜெபங்கள்" : "Novena Prayers", style: TextStyle(color: textColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context); 
                Navigator.push(context, MaterialPageRoute(builder: (context) => SpecificPrayerScreen(
                  category: novenaPrayersData, isTamil: widget.isTamil, liturgicalColor: mainColor
                )));
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),
            
            ListTile(
              leading: Icon(Icons.add_circle_outline, color: mainColor),
              title: Text(widget.isTamil ? "சிலுவைப் பாதை" : "Way of the Cross", style: TextStyle(color: textColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => SpecificPrayerScreen(
                  category: wayOfCrossData, isTamil: widget.isTamil, liturgicalColor: mainColor
                )));
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),
            
            ListTile(
              leading: Icon(Icons.adjust, color: mainColor),
              title: Text(widget.isTamil ? "பரிசுத்த ஜெபமாலை" : "Holy Rosary", style: TextStyle(color: textColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RosaryScreen(
                      isTamil: widget.isTamil,
                      liturgicalColor: mainColor,
                    ),
                  ),
                );
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),

            ListTile(
              leading: Icon(Icons.edit_note, color: mainColor),
              title: Text(widget.isTamil ? "ஜெப நாட்குறிப்பு" : "Prayer Journal", style: TextStyle(color: textColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PrayerJournalScreen(
                      isTamil: widget.isTamil,
                      liturgicalColor: mainColor,
                    ),
                  ),
                );
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),
            
            ListTile(
              leading: Icon(Icons.share, color: mainColor),
              title: Text(widget.isTamil ? "பகிர்" : "Share App", style: TextStyle(color: textColor)),
              onTap: () {
                Navigator.pop(context); 
                Share.share("Download Anbin Kaditham!");
              },
            ),
            ListTile(
              leading: Icon(Icons.info_outline, color: mainColor),
              title: Text(widget.isTamil ? "எங்களை பற்றி" : "About Us", style: TextStyle(color: textColor)),
              onTap: () {
                Navigator.pop(context); 
                Navigator.push(context, MaterialPageRoute(builder: (context) => AboutUsScreen(isTamil: widget.isTamil)));
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        iconTheme: IconThemeData(color: _getTextColorFor(currentColorName)),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.isTamil ? "அன்பின் கடிதம்" : "Anbin Kaditham",
            style: GoogleFonts.hindMadurai(fontSize: 22, fontWeight: FontWeight.bold, color: _getTextColorFor(currentColorName)),
          ),
        ),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2), 
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white30),
              ),
              child: Text(
                widget.isTamil ? "தமிழ்" : "English",
                style: GoogleFonts.hindMadurai(
                  fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white,
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.bookmarks, color: _getTextColorFor(currentColorName)),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const BookmarkScreen()));
            },
          ),
          IconButton(
            icon: Icon(Icons.settings, color: _getTextColorFor(currentColorName)),
            onPressed: () => _showSettingsModal(context, cardColor, textColor),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              
              // --- 1. MASS READINGS BUTTON ---
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MassReadingScreen(
                  isTamil: widget.isTamil,
                  dailyData: _currentData, 
                ))),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  decoration: BoxDecoration(color: mainColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))), 
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.isTamil ? "இன்றைய வாசகங்கள்" : "Daily Readings", style: GoogleFonts.hindMadurai(color: _getTextColorFor(currentColorName), fontWeight: FontWeight.bold, fontSize: 16)),
                      Icon(Icons.calendar_month, color: _getTextColorFor(currentColorName), size: 18),
                    ],
                  ),
                ),
              ),

              // --- 2. TODAY'S DATE CARD ---
              Builder(
                builder: (context) {
                  var data = _currentData ?? {
                    'date': DateFormat('dd-MM-yyyy').format(_selectedDate),
                    'color': 'green'
                  };
                  
                  String colorName = data['color'] ?? 'green';
                  Color litColor = LiturgicalThemeService.instance.parseLiturgicalColor(colorName);
                  Color badgeTextColor = _getTextColorFor(colorName);
                  String badgeText = _getTranslatedColorName(colorName);
                  String dateStr = data['date'] ?? "";
                  
                  String feastName = widget.isTamil 
                      ? (data['feast_ta'] ?? data['feast'] ?? "") 
                      : (data['feast_en'] != null && data['feast_en'].toString().isNotEmpty 
                          ? data['feast_en'] 
                          : data['feast'] ?? data['feast_ta'] ?? ""); 
                          
                  String seasonDisplay = _getTranslatedSeason(data['season'], widget.isTamil);
                  
                  String? r1 = data['reading1']; 
                  String? r2 = data['reading2'];
                  String? psalm = data['psalm']; 
                  String? alleluia = data['alleluia']; 
                  String? gospel = data['gospel'];
                  int tabIndex = 0;

                  return Container(
                    decoration: BoxDecoration(color: cardColor, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15)), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 3))]),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: _pickDate,
                          child: ListTile(
                            leading: const Icon(Icons.calendar_today_outlined, color: Colors.grey),
                            title: Text(dateStr, style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, color: textColor)),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: litColor, borderRadius: BorderRadius.circular(8), border: colorName.toLowerCase() == "white" ? Border.all(color: Colors.grey[300]!) : null),
                              child: Text(badgeText, style: TextStyle(color: badgeTextColor, fontWeight: FontWeight.bold, fontSize: 10)),
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity, 
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15), 
                          color: isDark ? Colors.brown[900] : const Color(0xFFFFF8E1), 
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(seasonDisplay, style: GoogleFonts.hindMadurai(color: const Color(0xFFFBC02D), fontWeight: FontWeight.bold, fontSize: 12)),
                              if(feastName.isNotEmpty) Text(feastName, style: GoogleFonts.hindMadurai(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
                            ],
                          )
                        ),
                        const SizedBox(height: 10),
                        if (r1 != null && r1.isNotEmpty) _buildReadingItem(1, widget.isTamil ? "முதல் வாசகம்" : "1st Reading", r1, context, litColor, textColor, subTextColor, tabIndex++),
                        if (psalm != null && psalm.isNotEmpty && psalm != "null") _buildReadingItem(2, widget.isTamil ? "பதிலுரைப் பாடல்" : "Psalm", psalm, context, litColor, textColor, subTextColor, tabIndex++, isText: true),
                        if (r2 != null && r2.isNotEmpty) _buildReadingItem(3, widget.isTamil ? "இரண்டாம் வாசகம்" : "2nd Reading", r2, context, litColor, textColor, subTextColor, tabIndex++),
                        if (alleluia != null && alleluia.isNotEmpty && alleluia != "null") _buildReadingItem(4, widget.isTamil ? "நற்செய்திக்கு முன் வாழ்த்தொலி" : "Gospel Acclamation", alleluia, context, litColor, textColor, subTextColor, tabIndex++, isText: true),
                        if (gospel != null && gospel.isNotEmpty) _buildReadingItem(5, widget.isTamil ? "நற்செய்தி" : "Gospel", gospel, context, litColor, textColor, subTextColor, tabIndex++),
                        const SizedBox(height: 10),
                      ],
                    ),
                  );
                }
              ),

              const SizedBox(height: 25),

              // --- 3. TODAY'S SAINT CARD ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                decoration: BoxDecoration(color: mainColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))), 
                child: Text(widget.isTamil ? "இன்றைய புனிதர்" : "Today's Saint", style: GoogleFonts.hindMadurai(color: _getTextColorFor(currentColorName), fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              
              FutureBuilder<Saint?>(
                future: _dailySaintFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data == null) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: cardColor, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15))),
                      child: Center(child: Text(widget.isTamil ? "தகவல் இல்லை" : "No Saint Info Today", style: const TextStyle(color: Colors.grey))),
                    );
                  }
                  
                  final saint = snapshot.data!;
                  String name = widget.isTamil && saint.nameTa.isNotEmpty ? saint.nameTa : saint.nameEn;
                  String bio = widget.isTamil && saint.bioTa.isNotEmpty ? saint.bioTa : saint.bioEn;
                  String imageUrl = getValidImageUrl(saint.imageUrl);

                  return Container(
                    decoration: BoxDecoration(color: cardColor, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15)), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 3))]),
                    child: Column(
                      children: [
                        ListTile(
                          onTap: () {
                            Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (context) => SaintsMainScreen(
                                isTamil: widget.isTamil, 
                                initialIndex: 0 
                              ))
                            );
                          },
                          leading: Container(
                            width: 50, 
                            height: 50, 
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.grey[200]),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: imageUrl.isEmpty 
                                ? const Icon(Icons.person, size: 25, color: Colors.grey)
                                : CachedNetworkImage(
                                    imageUrl: imageUrl,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.topCenter, 
                                    httpHeaders: const {
                                      "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/110.0.0.0 Safari/537.36",
                                    },
                                    errorWidget: (context, url, error) => const Icon(Icons.person, size: 25, color: Colors.grey),
                                  ),
                            ),
                          ),
                          title: Text(name, style: GoogleFonts.hindMadurai(fontSize: 16, fontWeight: FontWeight.bold, color: mainColor)),
                          subtitle: Text(bio, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.hindMadurai(fontSize: 12, color: subTextColor)),
                          trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context, 
                                      MaterialPageRoute(builder: (context) => SaintsMainScreen(
                                        isTamil: widget.isTamil, 
                                        initialIndex: 1
                                      ))
                                    );
                                  }, 
                                  icon: Icon(Icons.people, size: 18, color: _getTextColorFor(currentColorName)), 
                                  label: Text(widget.isTamil ? "அனைத்து புனிதர்கள்" : "All Saints"), 
                                  style: ElevatedButton.styleFrom(backgroundColor: mainColor, foregroundColor: _getTextColorFor(currentColorName))
                                )
                              ), 
                              const SizedBox(width: 10),
                              Container(
                                decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(8)), 
                                child: IconButton(
                                  icon: const Icon(Icons.share, color: Colors.white), 
                                  onPressed: () {Share.share("Today's Saint: $name\n\n$bio");}
                                )
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                }
              ),

              const SizedBox(height: 25),

              // --- 3.5. QUICK ACCESS MENU ---
              _buildQuickAccessSection(mainColor, cardColor, textColor, currentColorName),

              const SizedBox(height: 25),
              
              // --- 4. VERSE SECTION ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                decoration: BoxDecoration(color: mainColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))),
                child: Row(children: [Icon(Icons.auto_awesome, color: _getTextColorFor(currentColorName), size: 20), const SizedBox(width: 10), Text(widget.isTamil ? "இன்றைய இறைவார்த்தை" : "Today's Verse", style: GoogleFonts.hindMadurai(color: _getTextColorFor(currentColorName), fontWeight: FontWeight.bold, fontSize: 16))]),
              ),
              
              FutureBuilder(
                future: _dailyVerseFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data == null) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: cardColor, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15))),
                      child: Center(child: Text(widget.isTamil ? "இறைவார்த்தை இல்லை" : "No Verse Today", style: const TextStyle(color: Colors.grey))),
                    );
                  }
                  
                  final dynamic data = snapshot.data;
                  String verse = widget.isTamil ? (data['verse_ta'] ?? "") : (data['verse_en'] ?? "");
                  String ref = widget.isTamil ? (data['ref_ta'] ?? "") : (data['ref_en'] ?? "");

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: cardColor, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15)), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 3))]),
                    child: Column(children: [
                      Text("“$verse”", textAlign: TextAlign.center, style: GoogleFonts.hindMadurai(fontSize: 18, fontStyle: FontStyle.italic, color: textColor, height: 1.5)), 
                      const SizedBox(height: 15), 
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), 
                          decoration: BoxDecoration(color: mainColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)), 
                          child: Text(ref, style: TextStyle(fontWeight: FontWeight.bold, color: mainColor))
                        ), 
                        const SizedBox(width: 8), 
                        IconButton(icon: Icon(Icons.share, color: mainColor, size: 20), onPressed: () {Share.share("“$verse” - $ref");})
                      ])
                    ]),
                  );
                }
              ),
              
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAccessSection(
    Color mainColor,
    Color cardColor,
    Color textColor,
    String currentColorName,
  ) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          decoration: BoxDecoration(
            color: mainColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.grid_view_rounded, color: _getTextColorFor(currentColorName), size: 20),
              const SizedBox(width: 10),
              Text(
                widget.isTamil ? "விரைவு அணுகல்" : "Quick Access",
                style: GoogleFonts.hindMadurai(
                  color: _getTextColorFor(currentColorName),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(15),
              bottomRight: Radius.circular(15),
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 3)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQuickAccessItem(
                icon: Icons.church_outlined,
                label: widget.isTamil ? "நவநாள்" : "Novena",
                mainColor: mainColor,
                textColor: textColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SpecificPrayerScreen(
                      category: novenaPrayersData,
                      isTamil: widget.isTamil,
                      liturgicalColor: mainColor,
                    ),
                  ),
                ),
              ),
              _buildQuickAccessItem(
                icon: Icons.add_circle_outline,
                label: widget.isTamil ? "சிலுவைப்\nபாதை" : "Way of\nCross",
                mainColor: mainColor,
                textColor: textColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SpecificPrayerScreen(
                      category: wayOfCrossData,
                      isTamil: widget.isTamil,
                      liturgicalColor: mainColor,
                    ),
                  ),
                ),
              ),
              _buildQuickAccessItem(
                icon: Icons.adjust,
                label: widget.isTamil ? "ஜெபமாலை" : "Rosary",
                mainColor: mainColor,
                textColor: textColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RosaryScreen(
                      isTamil: widget.isTamil,
                      liturgicalColor: mainColor,
                    ),
                  ),
                ),
              ),
              _buildQuickAccessItem(
                icon: Icons.edit_note,
                label: widget.isTamil ? "ஜெப\nநாட்குறிப்பு" : "Prayer\nJournal",
                mainColor: mainColor,
                textColor: textColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PrayerJournalScreen(
                      isTamil: widget.isTamil,
                      liturgicalColor: mainColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAccessItem({
    required IconData icon,
    required String label,
    required Color mainColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: mainColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: mainColor, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.hindMadurai(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadingItem(int number, String title, String reference, BuildContext context, Color mainColor, Color textColor, Color subTextColor, int tabIndex, {bool isText = false}) {
    String displayContent = reference;
    if (isText && reference.length > 40) {
      displayContent = "${reference.substring(0, 40)}...";
    }

    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => MassReadingScreen(
          isTamil: widget.isTamil,
          dailyData: _currentData,
          initialTabIndex: tabIndex, 
        )));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), 
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            CircleAvatar(radius: 12, backgroundColor: mainColor, child: Text(number.toString(), style: TextStyle(color: _getTextColorFor(_currentData?['color']), fontSize: 12, fontWeight: FontWeight.bold))),
            const SizedBox(width: 15), 
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  Text(title, style: GoogleFonts.hindMadurai(fontSize: 12, color: subTextColor)),
                  const SizedBox(height: 2),
                  Text(displayContent, softWrap: true, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.hindMadurai(fontSize: 15, fontWeight: FontWeight.bold, color: mainColor, height: 1.3)), 
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.arrow_forward_ios, size: 12, color: gold),
          ],
        ),
      ),
    );
  }

  void _showSettingsModal(BuildContext context, Color cardColor, Color textColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(Icons.dark_mode, color: textColor),
            title: Text(widget.isTamil ? "இரவு முறை" : "Dark Mode", style: TextStyle(color: textColor)),
            trailing: ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeManager.themeMode,
              builder: (context, mode, child) => Switch(value: mode == ThemeMode.dark, activeThumbColor: gold, onChanged: (val) => ThemeManager.toggleTheme(val)),
            ),
          ),
          ListTile(
            leading: Icon(Icons.language, color: textColor),
            title: Text(widget.isTamil ? "மொழி (தமிழ்)" : "Language (English)", style: TextStyle(color: textColor)),
            trailing: Switch(value: widget.isTamil, activeThumbColor: gold, onChanged: (val) => LanguageManager.toggleLanguage(val)),
          ),
          ListTile(
            leading: Icon(Icons.notifications_active, color: gold),
            title: Text(widget.isTamil ? "மூவேளை ஜெப நினைவூட்டல்" : "Angelus Reminders (6AM, 12PM, 6PM)", style: TextStyle(color: textColor)),
            onTap: () async {
              Navigator.pop(context);
              await NotificationService.instance.init();
              await NotificationService.instance.scheduleAngelusReminders(widget.isTamil);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(widget.isTamil ? "மூவேளை ஜெப நினைவூட்டல் அமைக்கப்பட்டது!" : "Angelus reminders scheduled!"),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(Icons.share, color: gold),
            title: Text(widget.isTamil ? "பகிர்" : "Share App", style: TextStyle(color: textColor)),
            onTap: () {Navigator.pop(context); Share.share("Download Anbin Kaditham!");},
          ),
        ]),
      )
    );
  }
}