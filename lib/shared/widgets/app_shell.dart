import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/calendar/calendar_page.dart';
import '../../features/home/home_page.dart';
import '../../features/schedule/pages/schedule_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/todo/todo_page.dart';
import '../../features/weather/weather_page.dart';

import '../../core/auth/sync_service.dart';
import '../../core/background/background_manager.dart';

import 'glass_bottom_nav.dart';


class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
  });

  @override
  State<AppShell> createState() =>
      _AppShellState();
}


class _AppShellState
    extends State<AppShell> {

  static const String
      _backgroundTypeKey =
          'background_type';


  static const String
      _backgroundImageKey =
          'background_image';


  int _currentIndex = 0;


  BackgroundType _backgroundType =
      BackgroundType.defaultBackground;


  Uint8List? _backgroundImage;


  bool _showSchedulePage =
      false;


  @override
  void initState() {
    super.initState();

    _loadBackground();
  }


  // =====================================================
  // 背景を読み込む
  // =====================================================

  Future<void> _loadBackground() async {

    final prefs =
        await SharedPreferences
            .getInstance();


    final savedType =
        prefs.getString(
      _backgroundTypeKey,
    );


    // 写真背景のときだけ大きな画像データを読む
    final savedImage = savedType == 'photo'
        ? prefs.getString(
            _backgroundImageKey,
          )
        : null;


    BackgroundType type =
        BackgroundType.defaultBackground;


    Uint8List? image;


    if (savedType == 'gradient') {

      type =
          BackgroundType.gradient;
    }


    if (savedType == 'photo' &&
        savedImage != null) {

      try {

        type =
            BackgroundType.photo;


        image =
            base64Decode(
          savedImage,
        );

      } catch (_) {

        type =
            BackgroundType
                .defaultBackground;


        image =
            null;
      }
    }


    if (!mounted) {
      return;
    }


    setState(() {

      _backgroundType =
          type;


      _backgroundImage =
          image;
    });
  }


  // =====================================================
  // 画像を圧縮
  // =====================================================

  Future<Uint8List> _compressImage(
    Uint8List bytes,
  ) async {

    final decoded =
        img.decodeImage(
      bytes,
    );


    if (decoded == null) {

      return bytes;
    }


    final resized =
        img.copyResize(

      decoded,

      width:
          decoded.width > 1200
              ? 1200
              : decoded.width,
    );


    final compressed =
        img.encodeJpg(

      resized,

      quality: 60,
    );


    return Uint8List.fromList(
      compressed,
    );
  }


  // =====================================================
  // 背景を変更
  // =====================================================

  Future<void> _changeBackground(
    BackgroundType type,
    Uint8List? imageBytes,
  ) async {

    final prefs =
        await SharedPreferences
            .getInstance();


    Uint8List? image =
        imageBytes;


    switch (type) {

      case BackgroundType
          .defaultBackground:

        await prefs.remove(
          _backgroundImageKey,
        );


        image =
            null;


        break;


      case BackgroundType.gradient:

        await prefs.remove(
          _backgroundImageKey,
        );


        image =
            null;


        break;


      case BackgroundType.photo:

        if (imageBytes != null) {

          image =
              await _compressImage(
            imageBytes,
          );


          await prefs.setString(

            _backgroundImageKey,

            base64Encode(
              image,
            ),
          );
        }


        break;
    }


    await prefs.setString(

      _backgroundTypeKey,

      type.name,
    );


    if (!mounted) {
      return;
    }


    setState(() {

      _backgroundType =
          type;


      _backgroundImage =
          image;
    });
  }


  // =====================================================
  // ページ移動
  // =====================================================

  void _openWeather() {

    setState(() {

      _currentIndex =
          4;
    });
  }


  void _openCalendar() {

    setState(() {

      _currentIndex =
          1;
    });
  }


  void _openSchedule() {

    setState(() {

      _showSchedulePage =
          true;
    });
  }


  void _closeSchedule() {

    setState(() {

      _showSchedulePage =
          false;
    });
  }


  // =====================================================
  // 表示するページ
  // =====================================================

  Widget _buildPage() {

    if (_showSchedulePage) {

      return SchedulePage(

        onBack:
            _closeSchedule,
      );
    }


    switch (_currentIndex) {

      case 1:

        return const CalendarPage();


      case 2:

        return const TodoPage();


      case 3:

        return SettingsPage(

          backgroundType:
              _backgroundType,


          onBackgroundChanged:
              _changeBackground,
        );


      case 4:

        return WeatherPage(

          onBack: () {

            setState(() {

              _currentIndex =
                  0;
            });
          },
        );


      default:

        return HomePage(

          onWeatherTap:
              _openWeather,


          onDateTap:
              _openCalendar,


          onScheduleTap:
              _openSchedule,
        );
    }
  }


  // =====================================================
  // 背景
  // =====================================================

  Widget _buildBackground(
    BuildContext context,
  ) {

    // -----------------------------
    // 写真
    // -----------------------------

    if (_backgroundType ==
            BackgroundType.photo &&
        _backgroundImage != null) {

      final isDark =
          Theme.of(context).brightness ==
              Brightness.dark;

      // 写真は見せたまま、文字が浮かないよう薄い膜をかける
      return Positioned.fill(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(
              _backgroundImage!,
              fit: BoxFit.cover,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          Colors.black.withValues(alpha: 0.14),
                          Colors.black.withValues(alpha: 0.26),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.06),
                          Colors.white.withValues(alpha: 0.14),
                        ],
                ),
              ),
            ),
          ],
        ),
      );
    }


    // -----------------------------
    // グラデーション
    // -----------------------------

    if (_backgroundType ==
        BackgroundType.gradient) {

      final isDark =
          Theme.of(context)
                  .brightness ==
              Brightness.dark;


      return Positioned.fill(

        child: DecoratedBox(

          decoration:
              BoxDecoration(

            gradient:
                LinearGradient(

              begin:
                  Alignment.topLeft,


              end:
                  Alignment.bottomRight,


              colors: isDark

                  ? const [

                      Color(
                        0xFF111111,
                      ),

                      Color(
                        0xFF252525,
                      ),
                    ]

                  : const [

                      Color(
                        0xFFE8ECF1,
                      ),

                      Color(
                        0xFFF7F8FA,
                      ),
                    ],
            ),
          ),
        ),
      );
    }


    // -----------------------------
    // デフォルト
    // -----------------------------

    final isDark =
        Theme.of(context)
                .brightness ==
            Brightness.dark;


    return Positioned.fill(

      child: ColoredBox(

        color: isDark

            ? const Color(
                0xFF101114,
              )

            : const Color(
                0xFFF5F5F7,
              ),
      ),
    );
  }


  // =====================================================
  // build
  // =====================================================

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      extendBody:
          true,


      backgroundColor:
          Colors.transparent,


      body: Stack(

        children: [

          // =============================================
          // ① 背景
          // =============================================

          _buildBackground(
            context,
          ),


          // =============================================
          // ② ページ
          // =============================================

          Positioned.fill(

            child: Material(

              type:
                  MaterialType.transparency,


              child: ValueListenableBuilder<int>(
                valueListenable:
                    SyncService.instance.revision,
                builder: (context, revision, _) {
                  return KeyedSubtree(
                    key: ValueKey(revision),
                    child: _buildPage(),
                  );
                },
              ),
            ),
          ),
          // 左端スワイプで戻る
          if (_showSchedulePage || _currentIndex == 4)
            Positioned(
              left: 0, top: 0, bottom: 0, width: 44,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) > 200) {
                    setState(() {
                      _showSchedulePage = false;
                      _currentIndex = 0;
                    });
                  }
                },
              ),
            ),
        ],
      ),


      // ===============================================
      // ③ ナビゲーション
      // ===============================================

      bottomNavigationBar:

          _showSchedulePage ||
                  _currentIndex == 4

              ? null


              : GlassBottomNav(

                  currentIndex:
                      _currentIndex,


                  onTap: (index) {

                    setState(() {

                      _currentIndex =
                          index;
                    });
                  },
                ),
    );
  }
}
