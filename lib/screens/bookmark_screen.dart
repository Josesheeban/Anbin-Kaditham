import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import 'bible_reader_final.dart'; 

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  
  // Forces the FutureBuilder to re-query the database
  void _refresh() {
    setState(() {});
  }

  Future<void> _deleteBookmark(String ref) async {
    await DatabaseHelper.instance.removeBookmark(ref);
    _refresh();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Removed $ref"),
          duration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  void _openBookmark(Map<String, dynamic> item) {
    String refSignature = item['reference'] ?? "";
    String textContent = item['verse_text'] ?? item['content'] ?? "";

    try {
      final parts = refSignature.split('_');
      if (parts.length >= 3) {
        int bookId = int.parse(parts[0]);
        int chapter = int.parse(parts[1]);
        
        bool isTamil = textContent.contains(RegExp(r'[\u0B80-\u0BFF]'));
        final meta = DatabaseHelper.instance.getBookMetaById(bookId);
        
        if (meta != null && meta.isNotEmpty) {
          String resolvedBookName = isTamil ? (meta['tamil'] ?? meta['english']) : meta['english'];
          int totalChapters = meta['chapters'] ?? 50;

          if (mounted) {
            Navigator.push(
              context, 
              MaterialPageRoute(
                builder: (context) => BibleReaderFinal(
                  isTamil: isTamil,
                  bookIdentifier: bookId,
                  bookName: resolvedBookName, 
                  chapter: chapter, 
                  totalChapters: totalChapters,
                ),
              ),
            ).then((_) => _refresh()); // Automatically refresh when returning from reader
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reference format invalid")));
      }
    } catch (e) {
      print("Error opening bookmark: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color themeColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Saved Verses", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
        actions: [
          // ✅ Added a manual refresh button to bypass any caching issues
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
            tooltip: "Refresh List",
          ),
        ],
      ),
      // ✅ FutureBuilder ensures data is fetched properly
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseHelper.instance.getBookmarks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: themeColor));
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final bookmarks = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookmarks.length,
            itemBuilder: (context, index) {
              final item = bookmarks[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Colors.transparent, 
                  child: ListTile(
                    onTap: () => _openBookmark(item),
                    leading: CircleAvatar(
                      backgroundColor: themeColor.withValues(alpha: 0.1),
                      child: Icon(Icons.bookmark, color: themeColor),
                    ),
                    title: Text(item['title'] ?? "Reference", style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item['verse_text'] ?? "", maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _deleteBookmark(item['reference']),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bookmark_border, size: 70, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text("No saved verses yet", style: TextStyle(color: Colors.grey[500], fontSize: 18)),
        ],
      ),
    );
  }
}