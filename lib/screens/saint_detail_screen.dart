import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/saint_database_helper.dart'; 
import '../models/saint_model.dart'; 

class SaintDetailScreen extends StatelessWidget {
  final int saintId;
  final String saintName;
  final bool isTamil; 

  const SaintDetailScreen({
    super.key,
    required this.saintId,
    required this.saintName,
    required this.isTamil,
  });

  // 🔥 HELPER: Fixes broken Wikimedia links automatically
  String getValidImageUrl(String? url) {
    if (url == null || url.isEmpty) return "";
    String cleanUrl = url.trim();

    // Fix thumbnail links to get high-res original
    if (cleanUrl.contains("upload.wikimedia.org") && cleanUrl.contains("/thumb/")) {
      cleanUrl = cleanUrl.replaceAll("/thumb/", "/");
      int lastSlash = cleanUrl.lastIndexOf("/");
      if (lastSlash != -1) {
        cleanUrl = cleanUrl.substring(0, lastSlash);
      }
    }
    
    // Encode URL to handle special characters if not already encoded
    if (!cleanUrl.contains("%")) {
      return Uri.encodeFull(cleanUrl);
    }
    return cleanUrl;
  }

  @override
  Widget build(BuildContext context) {
    Color primaryColor = Theme.of(context).primaryColor;
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA),
      body: FutureBuilder<Saint?>(
        future: SaintDatabaseHelper.instance.getSaintById(saintId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Details not found"));
          }

          final saint = snapshot.data!;
          final String imageUrl = getValidImageUrl(saint.imageUrl);
          
          // Localization Logic
          final String name = isTamil && saint.nameTa.isNotEmpty ? saint.nameTa : saint.nameEn;
          final String bio = isTamil && saint.bioTa.isNotEmpty ? saint.bioTa : saint.bioEn;
          final String causeOfDeath = isTamil && saint.causeOfDeathTa.isNotEmpty ? saint.causeOfDeathTa : saint.causeOfDeathEn;
          final String miracles = isTamil && saint.miraclesTa.isNotEmpty ? saint.miraclesTa : saint.miraclesEn;
          final String feastLabel = isTamil ? "திருவிழா" : "Feast";
          final String livedLabel = isTamil ? "காலம்" : "Lived";

          return CustomScrollView(
            slivers: [
              // --- APP BAR WITH IMAGE ---
              SliverAppBar(
                expandedHeight: 300.0,
                pinned: true,
                backgroundColor: primaryColor,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.black26,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    name,
                    style: GoogleFonts.hindMadurai(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      shadows: [const Shadow(color: Colors.black, blurRadius: 10)],
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        // 🔥 FIX: Aligns image to top so head is not cut off
                        alignment: Alignment.topCenter, 
                        // 🔥 REQUIRED: Browser User-Agent
                        httpHeaders: const {
                          "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/110.0.0.0 Safari/537.36",
                        },
                        placeholder: (context, url) => Container(
                          color: Colors.grey[300],
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[300],
                          child: Icon(Icons.person, size: 80, color: Colors.grey[500]),
                        ),
                      ),
                      // Gradient Overlay
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black87],
                            stops: [0.6, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- CONTENT ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      
                      // 1. INFO CARDS ROW
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              context, 
                              Icons.calendar_month, 
                              feastLabel, 
                              saint.feastDay, 
                              cardColor, textColor
                            )
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoCard(
                              context, 
                              Icons.hourglass_bottom, 
                              livedLabel, 
                              "${saint.birth} - ${saint.death}", 
                              cardColor, textColor
                            )
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),

                      // 2. BIOGRAPHY
                      _buildSectionTitle(isTamil ? "வாழ்க்கை வரலாறு" : "Biography", primaryColor),
                      const SizedBox(height: 10),
                      Text(
                        bio,
                        style: GoogleFonts.hindMadurai(
                          fontSize: 16,
                          height: 1.6,
                          color: textColor.withValues(alpha: 0.9),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 3. EXTRA DETAILS
                      if (causeOfDeath.isNotEmpty) ...[
                        _buildDetailCard(
                          title: isTamil ? "இறப்புக்கான காரணம்" : "Cause of Death",
                          content: causeOfDeath,
                          icon: Icons.local_hospital,
                          color: Colors.redAccent,
                          cardColor: cardColor,
                          textColor: textColor,
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (miracles.isNotEmpty) ...[
                        _buildDetailCard(
                          title: isTamil ? "அற்புதங்கள்" : "Miracles",
                          content: miracles,
                          icon: Icons.auto_awesome,
                          color: Colors.amber[700]!,
                          cardColor: cardColor,
                          textColor: textColor,
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (saint.patronOf.isNotEmpty) ...[
                         _buildDetailCard(
                          title: isTamil ? "பாதுகாவலர்" : "Patron Of",
                          content: saint.patronOf,
                          icon: Icons.shield,
                          color: Colors.blueAccent,
                          cardColor: cardColor,
                          textColor: textColor,
                        ),
                      ],

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  Widget _buildSectionTitle(String title, Color color) {
    return Row(
      children: [
        Container(width: 4, height: 24, color: color, margin: const EdgeInsets.only(right: 8)),
        Text(
          title,
          style: GoogleFonts.hindMadurai(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, IconData icon, String title, String value, Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Theme.of(context).primaryColor),
              const SizedBox(width: 6),
              Text(title, style: GoogleFonts.hindMadurai(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value.isEmpty ? "-" : value,
            style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, fontSize: 14, color: textColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
    required Color cardColor,
    required Color textColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, fontSize: 16, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.hindMadurai(fontSize: 15, height: 1.5, color: textColor),
          ),
        ],
      ),
    );
  }
}