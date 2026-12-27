import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const lifeHubGreen =
      Color(0xFF34C759);

  static ThemeData lightTheme(Color accent) => _buildTheme(Brightness.light, accent);
  static ThemeData darkTheme(Color accent) => _buildTheme(Brightness.dark, accent);

  static ThemeData _buildTheme(
    Brightness brightness,
    Color accent,
  ) {
    final isDark =
        brightness == Brightness.dark;

    final textColor = isDark
        ? const Color(0xFFF3F4F6)
        : const Color(0xFF111827);

    final halo = [
      Shadow(color: isDark ? Colors.black.withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.95), blurRadius: 14),
      Shadow(color: isDark ? Colors.black.withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.95), blurRadius: 4),
    ];
    final secondaryTextColor = isDark
        ? const Color(0xFFD1D5DB)
        : const Color(0xFF1F2937);

    return ThemeData(
      useMaterial3: true,

      brightness: brightness,

      colorScheme:
          ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
      ).copyWith(
        primary: accent,
      ),

      // 背景はAppShell側で管理する
      scaffoldBackgroundColor:
          Colors.transparent,

      // =========================
      // 文字
      // =========================

      textTheme:
          GoogleFonts.notoSansTextTheme()
              .copyWith(
        headlineMedium:
            GoogleFonts.notoSans(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: textColor,
          shadows: halo,
        ),

        titleLarge:
            GoogleFonts.notoSans(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textColor,
          shadows: halo,
        ),

        titleMedium:
            GoogleFonts.notoSans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: secondaryTextColor,
          shadows: halo,
        ),

        bodyLarge:
            GoogleFonts.notoSans(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: secondaryTextColor,
        ),

        bodyMedium:
            GoogleFonts.notoSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isDark
              ? const Color(0xFF9CA3AF)
              : const Color(0xFF111827),
        ),
      ),

      // =========================
      // AppBar
      // =========================

      appBarTheme:
          AppBarTheme(
        backgroundColor:
            Colors.transparent,

        surfaceTintColor:
            Colors.transparent,

        elevation: 0,

        titleTextStyle:
            GoogleFonts.notoSans(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: textColor,
          shadows: halo,
        ),

        iconTheme:
            IconThemeData(
          color: textColor,
        ),
      ),

      // =========================
      // Card
      // =========================
      //
      // 重要：
      // カード自体を白くしない。
      // ガラス表現は AppCard が担当する。

      cardTheme:
          const CardThemeData(
        color: Colors.transparent,

        surfaceTintColor:
            Colors.transparent,

        shadowColor:
            Colors.transparent,

        elevation: 0,

        margin: EdgeInsets.zero,
      ),

      // =========================
      // Checkbox
      // =========================

      checkboxTheme:
          CheckboxThemeData(
        fillColor:
            WidgetStateProperty
                .resolveWith(
          (states) {
            if (states.contains(
              WidgetState.selected,
            )) {
              return accent;
            }

            return Colors.transparent;
          },
        ),

        checkColor:
            WidgetStateProperty.all(
          Colors.white,
        ),

        side: BorderSide(
          color: isDark
              ? Colors.grey.shade600
              : Colors.grey.shade400,

          width: 1.5,
        ),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(6),
        ),
      ),

      // =========================
      // Radio
      // =========================

      radioTheme:
          RadioThemeData(
        fillColor:
            WidgetStateProperty
                .resolveWith(
          (states) {
            if (states.contains(
              WidgetState.selected,
            )) {
              return accent;
            }

            return isDark
                ? Colors.grey.shade600
                : Colors.grey.shade400;
          },
        ),
      ),

      // =========================
      // Switch
      // =========================

      switchTheme:
          SwitchThemeData(
        thumbColor:
            WidgetStateProperty
                .resolveWith(
          (states) {
            if (states.contains(
              WidgetState.selected,
            )) {
              return Colors.white;
            }

            return Colors.grey;
          },
        ),

        trackColor:
            WidgetStateProperty
                .resolveWith(
          (states) {
            if (states.contains(
              WidgetState.selected,
            )) {
              return accent;
            }

            return Colors.grey;
          },
        ),
      ),
    );
  }
}
