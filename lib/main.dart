import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:async';

import 'core/auth/sync_service.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 日付の日本語初期化で最初の画面を待たせない
  initializeDateFormatting('ja_JP');

  runApp(const LifeHubApp());
}

class LifeHubApp extends StatefulWidget {
  const LifeHubApp({super.key});

  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);
  static final ValueNotifier<Color> accentColor =
      ValueNotifier(AppTheme.lifeHubGreen);

  @override
  State<LifeHubApp> createState() =>
      _LifeHubAppState();
}

class _LifeHubAppState
    extends State<LifeHubApp> {
  static const String _themeModeKey =
      'theme_mode';

  @override
  void initState() {
    super.initState();

    _loadThemeMode();

    // ログイン同期は画面表示を待たせない
    SyncService.instance.onThemeChanged = (mode) {
      LifeHubApp.themeMode.value = mode;
    };
    unawaited(SyncService.instance.init());
  }

  Future<void> _loadThemeMode() async {
    final prefs =
        await SharedPreferences
            .getInstance();

    final savedTheme =
        prefs.getString(
      _themeModeKey,
    );

    ThemeMode mode;

    switch (savedTheme) {
      case 'dark':
        mode = ThemeMode.dark;
        break;

      case 'system':
        mode = ThemeMode.system;
        break;

      case 'light':
      default:
        mode = ThemeMode.light;
        break;
    }

    LifeHubApp.themeMode.value =
        mode;
    final accent = prefs.getInt('accent_color');
    if (accent != null) LifeHubApp.accentColor.value = Color(accent);
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return ValueListenableBuilder<
        ThemeMode>(
      valueListenable:
          LifeHubApp.themeMode,

      builder: (
        context,
        mode,
        child,
      ) {
        return ValueListenableBuilder<Color>(
          valueListenable: LifeHubApp.accentColor,
          builder: (context, accent, _) => MaterialApp(
          title: 'LifeHub',

          debugShowCheckedModeBanner:
              false,

          theme: AppTheme.lightTheme(accent),

          darkTheme: AppTheme.darkTheme(accent),

          themeMode:
              mode,

          // テーマ切り替えの速さ
          themeAnimationDuration:
              const Duration(
            milliseconds: 150,
          ),

          // 切り替え方
          themeAnimationCurve:
              Curves.easeInOut,

          localizationsDelegates:
              const [
            GlobalMaterialLocalizations
                .delegate,

            GlobalWidgetsLocalizations
                .delegate,

            GlobalCupertinoLocalizations
                .delegate,
          ],

          supportedLocales:
              const [
            Locale('ja', 'JP'),
          ],

          home:
              const AppShell(),
        ),
        );
      },
    );
  }
}
