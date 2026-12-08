import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart'; 
import '../services/saint_database_helper.dart'; 
import '../models/saint_model.dart';
import 'saint_detail_screen.dart';

// 🔥 HELPER: Fixes broken links AND Special Characters
String getValidImageUrl(String? url) {
  if (url == null || url.isEmpty) return "";
  String cleanUrl = url.trim();

  // 1. Convert Wikimedia Thumbnails to Source URL
  if (cleanUrl.contains("upload.wikimedia.org") && cleanUrl.contains("/thumb/")) {
    cleanUrl = cleanUrl.replaceAll("/thumb/", "/");
    int lastSlash = cleanUrl.lastIndexOf("/");
    if (lastSlash != -1) {
      cleanUrl = cleanUrl.substring(0, lastSlash);
    }
  }

  // 2. Encode URL for special chars if not already encoded
  if (!cleanUrl.contains("%")) {
    return Uri.encodeFull(cleanUrl);
  }
  return cleanUrl;
}

class SaintsMainScreen extends StatefulWidget {
  final bool isTamil;
  final int initialIndex;

  const SaintsMainScreen({
    super.key, 
    required this.isTamil, 
    this.initialIndex = 0 
  });

  @override
  State<SaintsMainScreen> createState() => _SaintsMainScreenState();
}

class _SaintsMainScreenState extends State<SaintsMainScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2, 
      vsync: this, 
      initialIndex: widget.initialIndex
    );
  }

  @override
  Widget build(BuildContext context) {
    Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isTamil ? "புனிதர்கள்" : "Saints", 
          style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold)
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.hindMadurai(),
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: widget.isTamil ? "இன்றைய புனிதர்" : "Daily Saint"),
            Tab(text: widget.isTamil ? "அனைத்து புனிதர்கள்" : "All Saints"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // --- TAB 1: DAILY SAINT ---
          _DailySaintTab(isTamil: widget.isTamil),
          
          // --- TAB 2: ALL SAINTS ---
          _AllSaintsTab(isTamil: widget.isTamil),
        ],
      ),
    );
  }
}

// ==========================================
//   TAB 1: AUTOMATED DAILY SAINT
// ==========================================
class _DailySaintTab extends StatefulWidget {
  final bool isTamil;
  const _DailySaintTab({required this.isTamil});

  @override
  State<_DailySaintTab> createState() => _DailySaintTabState();
}

class _DailySaintTabState extends State<_DailySaintTab> {
  late Future<Saint?> _dailySaintFuture; 

  @override
  void initState() {
    super.initState();
    String todayId = DateFormat('MM-dd').format(DateTime.now());
    _dailySaintFuture = SaintDatabaseHelper.instance.getSaintByDate(todayId);
  }

  @override
  Widget build(BuildContext context) {
    String todayDate = widget.isTamil 
        ? DateFormat('dd MMMM', 'ta').format(DateTime.now()) 
        : DateFormat('MMMM dd').format(DateTime.now());

    return FutureBuilder<Saint?>(
      future: _dailySaintFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (!snapshot.hasData || snapshot.data == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today, size: 60, color: Colors.grey[300]),
                const SizedBox(height: 10),
                Text("No saint found for $todayDate", style: const TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        final saint = snapshot.data!; 
        String name = widget.isTamil && saint.nameTa.isNotEmpty ? saint.nameTa : saint.nameEn;
        String bio = widget.isTamil && saint.bioTa.isNotEmpty ? saint.bioTa : saint.bioEn;
        String patron = saint.patronOf;
        String imageUrl = getValidImageUrl(saint.imageUrl);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                todayDate.toUpperCase(),
                style: GoogleFonts.hindMadurai(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5),
              ),
              const SizedBox(height: 20),
              
              // --- IMAGE ---
              Container(
                height: 350, 
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5))],
                  color: Colors.grey[200],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: imageUrl.isEmpty 
                    ? const Center(child: Icon(Icons.person, size: 80, color: Colors.grey))
                    : CachedNetworkImage( 
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter, 
                        httpHeaders: const {
                          "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/110.0.0.0 Safari/537.36",
                        },
                        placeholder: (context, url) => Center(
                          child: CircularProgressIndicator(color: Theme.of(context).primaryColor)
                        ),
                        errorWidget: (context, url, error) {
                          return const Center(child: Icon(Icons.broken_image, size: 60, color: Colors.grey));
                        },
                      ),
                ),
              ),
              
              const SizedBox(height: 25),
              Text(name, style: GoogleFonts.hindMadurai(fontSize: 26, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              
              if (patron.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Theme.of(context).primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    widget.isTamil ? "பாதுகாவலர்: $patron" : "Patron of: $patron", 
                    style: GoogleFonts.hindMadurai(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600), 
                    textAlign: TextAlign.center
                  ),
                ),
              
              const SizedBox(height: 25),
              Text(bio, style: GoogleFonts.hindMadurai(fontSize: 16, height: 1.6), textAlign: TextAlign.center, maxLines: 6, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 20),
              
              ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context, isScrollControlled: true,
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                    builder: (ctx) => DraggableScrollableSheet(
                      initialChildSize: 0.7, minChildSize: 0.5, maxChildSize: 0.95, expand: false,
                      builder: (_, scrollController) => ListView(
                        controller: scrollController, padding: const EdgeInsets.all(24),
                        children: [
                          Text(widget.isTamil ? "வாழ்க்கை வரலாறு" : "Biography", style: GoogleFonts.hindMadurai(fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          Text(bio, style: GoogleFonts.hindMadurai(fontSize: 16, height: 1.6)),
                        ],
                      ),
                    )
                  );
                }, 
                icon: const Icon(Icons.book_outlined),
                label: Text(widget.isTamil ? "மேலும் படிக்க" : "Read Full Story"),
                style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
              )
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
//   TAB 2: ALL SAINTS DIRECTORY (Upgraded!)
// ==========================================
class _AllSaintsTab extends StatefulWidget {
  final bool isTamil;
  const _AllSaintsTab({required this.isTamil});

  @override
  State<_AllSaintsTab> createState() => _AllSaintsTabState();
}

class _AllSaintsTabState extends State<_AllSaintsTab> {
  List<Map<String, dynamic>> _allSaints = [];
  List<Map<String, dynamic>> _filteredSaints = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  
  int _selectedMonth = 0; // 0 = All

  // Month Labels
  final List<String> _monthsEn = ["All", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  final List<String> _monthsTa = ["அனைத்தும்", "ஜனவரி", "பிப்ரவரி", "மார்ச்", "ஏப்ரல்", "மே", "ஜூன்", "ஜூலை", "ஆகஸ்ட்", "செப்டம்பர்", "அக்டோபர்", "நவம்பர்", "டிசம்பர்"];

  @override
  void initState() {
    super.initState();
    _loadSaints();
  }

  Future<void> _loadSaints() async {
    final saints = await SaintDatabaseHelper.instance.getAllSaints();
    if (mounted) {
      setState(() {
        _allSaints = saints;
        _filteredSaints = saints;
        _isLoading = false;
      });
    }
  }

  // 🔥 Smart Filter: Handles both Search Text AND Selected Month
  void _applyFilters() {
    setState(() {
      _filteredSaints = _allSaints.where((saint) {
        // 1. Text Search Filter
        final nameEn = (saint['name_en'] ?? "").toLowerCase();
        final nameTa = (saint['name_ta'] ?? "").toLowerCase();
        final input = _searchController.text.toLowerCase();
        bool matchesSearch = input.isEmpty || nameEn.contains(input) || nameTa.contains(input);

        // 2. Month Filter
        bool matchesMonth = true;
        if (_selectedMonth != 0) {
          String feastDay = saint['feast_day'] ?? ""; 
          try {
            // If the DB stores "06-03", parsing the first part gets '6'
            int month = int.parse(feastDay.split('-')[0]);
            matchesMonth = (month == _selectedMonth);
          } catch (e) {
            // Fallback if stored differently
            matchesMonth = feastDay.toLowerCase().contains(_monthsEn[_selectedMonth].toLowerCase());
          }
        }

        return matchesSearch && matchesMonth;
      }).toList();
    });
  }

  // 🔥 Format "06-03" to "June 3rd" or "ஜூன் 3"
  String getOrdinalDate(String? dateStr, bool isTamil) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      List<String> parts = dateStr.split('-');
      if (parts.length >= 2) {
        int month = int.parse(parts[0]);
        int day = int.parse(parts[1]);
        
        if (isTamil) {
           return "${_monthsTa[month]} $day"; // Output: "ஜூன் 3"
        } else {
           DateTime dummyDate = DateTime(2000, month, day);
           String monthName = DateFormat('MMMM').format(dummyDate);
           String suffix = 'th';
           if (day % 10 == 1 && day != 11) {
             suffix = 'st';
           } else if (day % 10 == 2 && day != 12) suffix = 'nd';
           else if (day % 10 == 3 && day != 13) suffix = 'rd';
           
           return "$monthName $day$suffix"; // Output: "June 3rd"
        }
      }
      return dateStr;
    } catch (e) {
      return dateStr; // Returns original if it fails
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    Color primaryColor = Theme.of(context).primaryColor;

    return Column(
      children: [
        // --- Search Bar ---
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => _applyFilters(),
            decoration: InputDecoration(
              hintText: widget.isTamil ? "புனிதரைத் தேடுக..." : "Search saints...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),

        // --- Horizontal Month Filter ---
        SizedBox(
          height: 45,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 13, // 1 for "All" + 12 Months
            itemBuilder: (context, index) {
              bool isSelected = _selectedMonth == index;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(
                    widget.isTamil ? _monthsTa[index] : _monthsEn[index],
                    style: TextStyle(
                      color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: primaryColor,
                  backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                  showCheckmark: false,
                  onSelected: (selected) {
                    setState(() {
                      _selectedMonth = index;
                      _applyFilters();
                    });
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // --- Saints List ---
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredSaints.isEmpty 
                ? Center(child: Text(widget.isTamil ? "புனிதர்கள் யாரும் இல்லை" : "No saints found"))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredSaints.length,
                    itemBuilder: (context, index) {
                      final saint = _filteredSaints[index];
                      // Handle Language Name
                      String name = widget.isTamil 
                          ? ((saint['name_ta'] != null && saint['name_ta'].toString().isNotEmpty) ? saint['name_ta'] : saint['name_en']) 
                          : saint['name_en'];
                          
                      // Format the date!
                      String displayDate = getOrdinalDate(saint['feast_day'], widget.isTamil);

                      return Card(
                        color: cardColor, margin: const EdgeInsets.only(bottom: 10), elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: CircleAvatar(
                            backgroundColor: primaryColor.withValues(alpha: 0.1),
                            child: Text(
                              "${index + 1}", 
                              style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                          title: Text(name, style: GoogleFonts.hindMadurai(fontWeight: FontWeight.w600)),
                          subtitle: Text(displayDate, style: GoogleFonts.hindMadurai(fontSize: 12, color: Colors.grey)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                          onTap: () {
                            Navigator.push(
                              context, 
                              MaterialPageRoute(
                                builder: (context) => SaintDetailScreen(
                                  saintId: saint['id'], 
                                  saintName: name,
                                  isTamil: widget.isTamil,
                                )
                              )
                            );
                          },
                        ),
                      );
                    },
                  ),
        ),
      ],
    );
  }
}