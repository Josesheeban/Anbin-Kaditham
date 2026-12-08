import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutUsScreen extends StatelessWidget {
  final bool isTamil;

  const AboutUsScreen({super.key, required this.isTamil});

  @override
  Widget build(BuildContext context) {
    Color mainColor = Theme.of(context).primaryColor;
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA);
    Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = isDark ? Colors.white : Colors.black87;
    Color gold = const Color(0xFFD4AF37);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTamil ? "எங்களை பற்றி" : "About Us",
          style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      // Wrapped with SingleChildScrollView for scrollability
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- App Logo / Icon ---
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: mainColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.church, size: 80, color: gold),
                ),
                const SizedBox(height: 20),
                
                // --- App Title ---
                Text(
                  isTamil ? "அன்பின் கடிதம்" : "Anbin Kaditham",
                  style: GoogleFonts.hindMadurai(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: mainColor,
                  ),
                ),
                const SizedBox(height: 5),
                
                // --- Version ---
                Text(
                  "Version 1.0.0",
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
                const SizedBox(height: 30),
                
                // --- Description Card ---
                Card(
                  color: cardColor,
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      isTamil
                          ? "இந்தச் செயலி கத்தோலிக்க திருச்சபையின் அன்றாட வாசகங்கள், புனிதர்களின் வாழ்க்கை வரலாறு, மற்றும் முக்கிய ஜெபங்களை அனைவரும் எளிதாகப் படித்துப் பயன்பெறும் வகையில் உருவாக்கப்பட்டுள்ளது. இறைவனின் வார்த்தை உங்கள் இதயங்களில் நிலைத்திருக்கட்டும்."
                          : "This app is designed to help everyone easily access daily Catholic mass readings, lives of saints, and essential prayers. May the Word of God dwell in your hearts.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.hindMadurai(
                        fontSize: 16,
                        height: 1.8,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
                
                // Replaced Spacer with SizedBox for scroll view compatibility
                const SizedBox(height: 40),
                
                // --- Developed By Section ---
                Text(
                  isTamil ? "உருவாக்கம்:" : "Developed by",
                  style: GoogleFonts.hindMadurai(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "ChristCoders",
                  style: GoogleFonts.hindMadurai(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: mainColor,
                    letterSpacing: 1.2,
                  ),
                ),
                
                const SizedBox(height: 20),

                // --- Footer ---
                Text(
                  isTamil ? "இறைவனுக்கே மகிமை" : "Glory to God",
                  style: GoogleFonts.hindMadurai(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: gold,
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}