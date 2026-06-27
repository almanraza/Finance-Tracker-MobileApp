import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Color Palette ────────────────────────────────────────────────────────────
class AppColors {
  // Backgrounds (dark navy)
  static const bgBase = Color(0xFF0B0F1A);
  static const bgSurface = Color(0xFF111827);
  static const bgCard = Color(0xFF1A2235);
  static const bgCard2 = Color(0xFF1F2A42);
  static const bgGlass = Color(0x801A2235);

  // Borders
  static const border = Color(0xFF1E293B);
  static const border2 = Color(0xFF2D3748);

  // Text
  static const t1 = Color(0xFFF1F5F9);
  static const t2 = Color(0xFF94A3B8);
  static const t3 = Color(0xFF475569);

  // Accents
  static const blue = Color(0xFF4F8EF7);
  static const blue2 = Color(0xFF2563EB);
  static const purple = Color(0xFF8B5CF6);
  static const green = Color(0xFF10B981);
  static const red = Color(0xFFEF4444);
  static const amber = Color(0xFFF59E0B);
  static const pink = Color(0xFFEC4899);
  static const teal = Color(0xFF14B8A6);
  static const indigo = Color(0xFF6366F1);
  static const orange = Color(0xFFF97316);

  // Category colors
  static const Map<String, Color> category = {
    'Food & Dining': orange,
    'Transport': blue,
    'Shopping': purple,
    'Bills & Utilities': red,
    'Health': green,
    'Entertainment': pink,
    'Education': indigo,
    'Travel': teal,
    'Personal Care': amber,
    'Income': green,
    'Other': Color(0xFF64748B),
  };

  static Color cat(String? c) => category[c] ?? category['Other']!;
}

// ─── Gradients ────────────────────────────────────────────────────────────────
class AppGradients {
  static const balanceCard = LinearGradient(
    colors: [Color(0xFF1E3A6E), Color(0xFF1A1A4E), Color(0xFF0D1F3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const primaryBtn = LinearGradient(
    colors: [AppColors.blue, AppColors.blue2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const fab = LinearGradient(
    colors: [AppColors.blue, AppColors.purple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static final glassBorder = LinearGradient(
    colors: [Colors.white.withOpacity(0.12), Colors.white.withOpacity(0.04)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─── Decorations ─────────────────────────────────────────────────────────────
class AppDecorations {
  static BoxDecoration card({Color? color, double radius = 16}) =>
      BoxDecoration(
        color: color ?? AppColors.bgCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border),
      );

  static BoxDecoration glass({double radius = 16}) => BoxDecoration(
        color: AppColors.bgGlass,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border2),
      );

  static BoxDecoration gradientCard({double radius = 20}) => BoxDecoration(
        gradient: AppGradients.balanceCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.blue.withOpacity(0.2)),
      );

  static BoxDecoration icon(Color color, {double radius = 12}) => BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(radius),
      );
}

// ─── Text Styles ──────────────────────────────────────────────────────────────
class AppText {
  static TextStyle display(double size,
          {FontWeight w = FontWeight.w700, Color? color}) =>
      GoogleFonts.inter(
          fontSize: size,
          fontWeight: w,
          color: color ?? AppColors.t1,
          letterSpacing: size > 24 ? -0.8 : 0);

  static TextStyle body(double size,
          {FontWeight w = FontWeight.w400, Color? color}) =>
      GoogleFonts.inter(
          fontSize: size, fontWeight: w, color: color ?? AppColors.t2);

  static TextStyle label({Color? color}) => GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: color ?? AppColors.t3,
      letterSpacing: 0.5);
}

// ─── Theme ───────────────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bgBase,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.blue,
          secondary: AppColors.purple,
          error: AppColors.red,
          surface: AppColors.bgSurface,
          onPrimary: Colors.white,
          onSurface: AppColors.t1,
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bgBase,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          titleTextStyle: GoogleFonts.inter(
              fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.t1),
          iconTheme: const IconThemeData(color: AppColors.t1),
        ),
        cardTheme: CardThemeData(
          color: AppColors.bgCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.bgCard,
          hintStyle: GoogleFonts.inter(color: AppColors.t3, fontSize: 14),
          labelStyle: GoogleFonts.inter(color: AppColors.t2, fontSize: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.red),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.blue,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle:
                GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
            elevation: 0,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.bgSurface,
          selectedItemColor: AppColors.blue,
          unselectedItemColor: AppColors.t3,
        ),
      );
}
