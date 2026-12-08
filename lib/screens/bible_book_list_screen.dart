import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import 'bible_reader_final.dart';

class BibleBookListScreen extends StatefulWidget {
  final bool isTamil;
  final Color? liturgicalColor; // ✅ Added liturgicalColor parameter

  const BibleBookListScreen({
    super.key, 
    required this.isTamil, 
    this.liturgicalColor,
  });

  @override
  State<BibleBookListScreen> createState() => _BibleBookListScreenState();
}

class _BibleBookListScreenState extends State<BibleBookListScreen> {
  int _selectedTabIndex = 0;
  List<Map<String, dynamic>> _books = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  // ✅ CRITICAL FIX: Forces the list to refresh when the global language toggles
  @override
  void didUpdateWidget(covariant BibleBookListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isTamil != widget.isTamil) {
      _loadBooks();
    }
  }

  void _loadBooks() {
    setState(() => _isLoading = true);
    String testamentStr = _selectedTabIndex == 0 ? "Old" : "New";
    
    // Unified access through DatabaseHelper
    final data = DatabaseHelper.instance.getBooksMetadata(widget.isTamil, testamentStr);
    
    setState(() {
      _books = data;
      _isLoading = false;
    });
  }

  void _onBookTap(Map<String, dynamic> book, Color mainColor) {
    final int bookId = book['id'];
    final String displayTitle = book['name'];
    final int totalChapters = book['total_chapters'] ?? 1;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => _buildChapterGrid(bookId, displayTitle, totalChapters, mainColor),
    );
  }

  Widget _buildChapterGrid(int bookId, String title, int total, Color mainColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          Expanded(
            child: GridView.builder(
              itemCount: total,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5, mainAxisSpacing: 10, crossAxisSpacing: 10
              ),
              itemBuilder: (context, index) {
                int ch = index + 1;
                return InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(
                      builder: (context) => BibleReaderFinal(
                        isTamil: widget.isTamil,
                        bookIdentifier: bookId,
                        bookName: title,
                        chapter: ch,
                        totalChapters: total,
                      ),
                    ));
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: mainColor.withValues(alpha: 0.1), // ✅ Matches liturgical color
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "$ch", 
                      style: TextStyle(fontWeight: FontWeight.bold, color: mainColor) // ✅ Matches liturgical color
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Resolves the active color prioritizing the passed property, then falling back to theme
    Color mainColor = widget.liturgicalColor ?? Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isTamil ? "திருவிவிலியம்" : "Holy Bible", style: const TextStyle(color: Colors.white)),
        backgroundColor: mainColor, // ✅ Dynamic background
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Tab Toggle
          Container(
            color: mainColor, // ✅ Dynamic background
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                _buildTab(0, widget.isTamil ? "பழைய ஏற்பாடு" : "Old Testament", mainColor),
                _buildTab(1, widget.isTamil ? "புதிய ஏற்பாடு" : "New Testament", mainColor),
              ],
            ),
          ),
          Expanded(
            child: _isLoading 
                ? Center(child: CircularProgressIndicator(color: mainColor)) // ✅ Dynamic loading indicator
                : ListView.builder(
                    itemCount: _books.length,
                    itemBuilder: (context, i) => ListTile(
                      title: Text(
                        _books[i]['name'],
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                      onTap: () => _onBookTap(_books[i], mainColor), // Pass color to bottom sheet
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title, Color mainColor) {
    bool isSelected = _selectedTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
            _loadBooks();
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white.withValues(alpha: 0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            title, 
            textAlign: TextAlign.center, 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
          ),
        ),
      ),
    );
  }
}