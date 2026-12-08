import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CustomHeader extends StatelessWidget {
  const CustomHeader({super.key});

  @override
  Widget build(BuildContext context) {
    // Format: "Tuesday, December 9, 2025"
    String formattedDate = DateFormat('EEEE, MMMM d, y').format(DateTime.now());

    return Container(
      padding: EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 30),
      decoration: BoxDecoration(
        // The Gradient from the screenshot
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8A56AC), // Deep Purple
            Color(0xFF9F6CC6), // Lighter Purple
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(color: Colors.deepPurple.withValues(alpha: 0.3), blurRadius: 10, offset: Offset(0, 5))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Side: Title and Date
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.menu_book, color: Colors.white, size: 28),
                  SizedBox(width: 10),
                  Text("Arul Vaasanam", 
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 38.0),
                child: Text(formattedDate, 
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))
                ),
              ),
            ],
          ),
          
          // Right Side: Login and Settings Icons
          Row(
            children: [
              _buildHeaderIcon(Icons.login), // Login/Arrow icon
              SizedBox(width: 10),
              _buildHeaderIcon(Icons.settings_outlined), // Settings icon
            ],
          )
        ],
      ),
    );
  }

  // Helper for the circular header buttons
  Widget _buildHeaderIcon(IconData icon) {
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}