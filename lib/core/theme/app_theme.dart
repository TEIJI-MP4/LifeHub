import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const lifeHubGreen =
      Color(0xFF34C759);

  // テーマは一度だけ作って使い回す
  static final ThemeData lightTheme =
      _buildTheme(
    Brightness.light,
  );

  static final ThemeData darkTheme =
      _buildTheme(
    Brightness.dark,
  );

  static ThemeData _buildTheme(
    Brightness brightness,
  ) {
    final isDark =
        brightness == Brightness.dark;

    final textColor = isDark
        ? const Color(0xFFF3F4F6)
        : const Color(0xFF111827);

    final secondaryTextColor = isDark
        ? const Color(0xFFD1D5DB)
        : const Color(0xFF1F2937);

    return ThemeData(
      useMaterial3: true,

      brightness: brightness,

      colorScheme:
          ColorScheme.fromSeed(
        seedColor: lifeHubGreen,
        brightness: brightness,
      ).copyWith(
        primary: lifeHubGreen,
      ),

      // 背景はAppShell側で管理する
      scaffoldBackgroundColor:
          Colors.transparent,

      // =========================
      // 文字
      // =========================

      textTheme:
          GoogleFonts.notoSansTextTheme().apply(fontWeightDelta: 2)
              .copyWith(
        headlineMedium:
            GoogleFonts.notoSans(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),

        titleLarge:
            GoogleFonts.notoSans(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),

        titleMedium:
            GoogleFonts.notoSans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: secondaryTextColor,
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
              return lifeHubGreen;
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
              return lifeHubGreen;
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
              return lifeHubGreen;
            }

            return Colors.grey;
          },
        ),
      ),
    );
  }
}
