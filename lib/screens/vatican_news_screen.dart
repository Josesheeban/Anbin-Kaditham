import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webfeed_plus/webfeed_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';

class VaticanNewsScreen extends StatefulWidget {
  final Color? liturgicalColor; // Accepts passed color

  const VaticanNewsScreen({super.key, this.liturgicalColor});

  @override
  State<VaticanNewsScreen> createState() => _VaticanNewsScreenState();
}

class _VaticanNewsScreenState extends State<VaticanNewsScreen> {
  RssFeed? _feed;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVaticanNews();
  }

  Future<void> _loadVaticanNews() async {
    setState(() => _isLoading = true);
    try {
      // Fetching the official Tamil RSS feed from Vatican News
      final response = await http.get(Uri.parse('https://www.vaticannews.va/ta.rss.xml'));
      
      if (response.statusCode == 200) {
        final feed = RssFeed.parse(response.body);
        if (mounted) {
          setState(() {
            _feed = feed;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error loading Vatican News: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openArticle(String? urlString) async {
    if (urlString == null || urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("செய்தியைத் திறக்க முடியவில்லை")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ CRITICAL FIX: Fall back to the globally synced Theme color instead of hardcoded red
    Color themeColor = widget.liturgicalColor ?? Theme.of(context).primaryColor; 

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          "வத்திக்கான் செய்திகள்",
          style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold),
        ),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVaticanNews,
          )
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: themeColor))
          : _feed == null || _feed!.items == null || _feed!.items!.isEmpty
              ? Center(
                  child: Text(
                    "தற்போதைய செய்திகள் கிடைக்கவில்லை.",
                    style: GoogleFonts.hindMadurai(fontSize: 18, color: Colors.grey),
                  ),
                )
              : RefreshIndicator(
                  color: themeColor,
                  onRefresh: _loadVaticanNews,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _feed!.items!.length,
                    itemBuilder: (context, index) {
                      final item = _feed!.items![index];
                      
                      // Format the date slightly if it exists
                      String dateStr = item.pubDate != null 
                          ? "${item.pubDate!.day}-${item.pubDate!.month}-${item.pubDate!.year}"
                          : "";

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openArticle(item.link),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.newspaper, size: 20, color: themeColor),
                                    const SizedBox(width: 8),
                                    Text(
                                      dateStr,
                                      style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item.title ?? "தலைப்பு இல்லை",
                                  style: GoogleFonts.hindMadurai(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.description?.replaceAll(RegExp(r'<[^>]*>'), '').trim() ?? "",
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.hindMadurai(
                                    fontSize: 15,
                                    color: Colors.grey[700],
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    "மேலும் படிக்க ➔",
                                    style: GoogleFonts.hindMadurai(
                                      color: themeColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}