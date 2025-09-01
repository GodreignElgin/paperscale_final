import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFFE1A85E);
  static const Color inputBackground = Color(0xFFEEEEEE);
  static const Color backgroundColor = Color(0xFFFAF9F6);
}

class AppStyles {

  static TextStyle get logoStyle => GoogleFonts.baumans(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static TextStyle get sloganStyle => GoogleFonts.inter(
    fontSize: 16,
    color: Colors.grey[600],
  );

  static TextStyle get poweredByStyle => GoogleFonts.sono(
    fontSize: 16,
    color: Colors.grey[600],
  );
}