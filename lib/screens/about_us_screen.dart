import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsScreen extends StatelessWidget {
  final bool isTamil;

  static const String _privacyPolicyUrl =
      'https://josesheeban.github.io/Anbin-Kaditham/privacy.html';

  const AboutUsScreen({super.key, required this.isTamil});

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.hindMadurai()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final Uri uri = Uri.parse(_privacyPolicyUrl);
    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _copyToClipboard(
          context,
          _privacyPolicyUrl,
          isTamil
              ? 'தனியுரிமைக் கொள்கை இணைப்பு நகலெடுக்கப்பட்டது'
              : 'Privacy Policy link copied to clipboard',
        );
      }
    } catch (_) {
      if (context.mounted) {
        _copyToClipboard(
          context,
          _privacyPolicyUrl,
          isTamil
              ? 'தனியுரிமைக் கொள்கை இணைப்பு நகலெடுக்கப்பட்டது'
              : 'Privacy Policy link copied to clipboard',
        );
      }
    }
  }

  Widget _buildCard({required Color cardColor, required Widget child}) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        color: cardColor,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = Theme.of(context).primaryColor;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor =
        isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA);
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    const Color gold = Color(0xFFD4AF37);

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
          isTamil ? "எங்களைப் பற்றி" : "About Us",
          style: GoogleFonts.hindMadurai(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // --- App Logo / Icon ---
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: mainColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.church, size: 72, color: gold),
                ),
                const SizedBox(height: 16),

                // --- App Title ---
                Text(
                  isTamil ? "அன்பின் கடிதம்" : "Anbin Kaditham",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.hindMadurai(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: mainColor,
                  ),
                ),
                const SizedBox(height: 4),

                // --- Version ---
                Text(
                  "Version 1.0.0",
                  style: TextStyle(color: Colors.grey[600], fontSize: 15),
                ),
                const SizedBox(height: 24),

                // --- Description Card ---
                _buildCard(
                  cardColor: cardColor,
                  child: Text(
                    isTamil
                        ? "இந்தச் செயலி கத்தோலிக்க திருச்சபையின் அன்றாட வாசகங்கள், புனிதர்களின் வாழ்க்கை வரலாறு, மற்றும் முக்கிய ஜெபங்களை அனைவரும் எளிதாகப் படித்துப் பயன்பெறும் வகையில் உருவாக்கப்பட்டுள்ளது. இறைவனின் வார்த்தை உங்கள் இதயங்களில் நிலைத்திருக்கட்டும்."
                        : "This app is designed to help everyone easily access daily Catholic mass readings, lives of saints, and essential prayers. May the Word of God dwell in your hearts.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.hindMadurai(
                      fontSize: 15.5,
                      height: 1.65,
                      color: textColor,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Contact Us & Privacy Policy Card ---
                _buildCard(
                  cardColor: cardColor,
                  child: Column(
                    children: [
                      Text(
                        isTamil ? "தொடர்பு கொள்ள" : "Contact Us",
                        style: GoogleFonts.hindMadurai(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: mainColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isTamil
                            ? "உங்கள் கருத்துகள், ஆலோசனைகள் மற்றும் சந்தேகங்களுக்கு எங்களைத் தொடர்பு கொள்ளவும்:"
                            : "For feedback, suggestions, or support, reach out via email:",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.hindMadurai(
                          fontSize: 14,
                          height: 1.5,
                          color: textColor.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () => _copyToClipboard(
                          context,
                          'josesheeban@gmail.com',
                          isTamil
                              ? 'மின்னஞ்சல் முகவரி நகலெடுக்கப்பட்டது'
                              : 'Email address copied to clipboard',
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: mainColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: mainColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.email_outlined,
                                  size: 20, color: mainColor),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'josesheeban@gmail.com',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: mainColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.copy_rounded,
                                  size: 18, color: mainColor),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Divider(color: Colors.grey.withValues(alpha: 0.25)),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _openPrivacyPolicy(context),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.privacy_tip_outlined,
                                size: 20,
                                color: mainColor,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  isTamil
                                      ? "தனியுரிமைக் கொள்கை"
                                      : "Privacy Policy",
                                  style: GoogleFonts.hindMadurai(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: mainColor,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.open_in_new_rounded,
                                size: 16,
                                color: mainColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // --- Copyright & Attribution Card ---
                _buildCard(
                  cardColor: cardColor,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.copyright_rounded,
                              size: 20, color: mainColor),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              isTamil ? "பதிப்புரிமை" : "Copyright",
                              style: GoogleFonts.hindMadurai(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: mainColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isTamil
                            ? "© 2026 ஷீபன் ஜோஸ். அனைத்து உரிமைகளும் பாதுகாக்கப்பட்டவை."
                            : "© 2026 Sheeban Jose. All rights reserved.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.hindMadurai(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isTamil
                            ? "அன்பின் கடிதம் ஒரு தனிப்பட்ட கத்தோலிக்க பக்திச் செயலியாகும். இது வத்திக்கான் அல்லது எந்தவொரு மறைமாவட்டத்தின் அதிகாரப்பூர்வ வெளியீடு அல்ல. திருவிவிலியப் பகுதிகள், வழிபாட்டு வாசகங்கள் மற்றும் பொதுச் செய்திகள் (Vatican News) அந்தந்த உரிமையாளர்களுக்கு உரியவை."
                            : "Anbin Kaditham is an independent Catholic devotional app and is not an official publication of the Holy See or any diocese. Scripture texts, liturgical readings, and public news feeds (such as Vatican News) remain the property of their respective copyright holders.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.hindMadurai(
                          fontSize: 13,
                          height: 1.6,
                          color: textColor.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Divider(color: Colors.grey.withValues(alpha: 0.25)),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: () => showLicensePage(
                          context: context,
                          applicationName:
                              isTamil ? 'அன்பின் கடிதம்' : 'Anbin Kaditham',
                          applicationVersion: '1.0.0',
                          applicationLegalese:
                              '© 2026 Sheeban Jose. All rights reserved.',
                        ),
                        icon: Icon(Icons.description_outlined,
                            size: 18, color: mainColor),
                        label: Text(
                          isTamil
                              ? 'திறந்த மூல உரிமங்கள்'
                              : 'Open Source Licenses',
                          style: GoogleFonts.hindMadurai(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: mainColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // --- Developed By Section ---
                Text(
                  isTamil ? "உருவாக்கம்:" : "Developed by",
                  style: GoogleFonts.hindMadurai(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isTamil ? "ஷீபன் ஜோஸ்" : "Sheeban Jose",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.hindMadurai(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: mainColor,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 16),

                // --- Footer ---
                Text(
                  isTamil ? "இறைவனுக்கே மகிமை" : "Glory to God",
                  style: GoogleFonts.hindMadurai(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: gold,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}