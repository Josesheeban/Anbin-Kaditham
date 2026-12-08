import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';

class MenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap; // NEW: Function to run when clicked

  const MenuCard({super.key, 
    required this.title, 
    required this.icon, 
    required this.color, 
    required this.iconColor,
    required this.onTap, // NEW: Require this
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector( // NEW: Detects the tap
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: Offset(0, 5))]
            ),
            child: Icon(icon, size: 32, color: iconColor),
          ),
        ),
        SizedBox(height: 8),
        Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.cardText)),
      ],
    );
  }
}