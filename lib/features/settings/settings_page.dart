import 'dart:typed_data';
import '../../core/app_version.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/auth/sync_service.dart';
import '../../core/background/background_manager.dart';
import '../auth/login_page.dart';
import '../../main.dart';
import '../../shared/widgets/app_card.dart';

class SettingsPage extends StatelessWidget {
  final BackgroundType backgroundType;
  final Function(BackgroundType, Uint8List?) onBackgroundChanged;

  const SettingsPage({
    super.key,
    required this.backgroundType,
    required this.onBackgroundChanged,
  });

  Future<void> _pickImage() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      withData: true,
    );

    final bytes = result?.files.single.bytes;

    if (bytes != null) {
      onBackgroundChanged(
        BackgroundType.photo,
        bytes,
      );
    }
  }

  Future<void> _changeTheme(ThemeMode mode) async {
    LifeHubApp.themeMode.value = mode;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'theme_mode',
      mode.name,
    );

    SyncService.instance.pushSoon();
  }

  Future<void> _signOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ログアウトする？'),
        content: const Text('この端末のデータは消えないよ。同期だけ止まるよ。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('やめる'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ログアウト'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await SyncService.instance.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Settings'), SizedBox(width: 8), Text(appVersion, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700))]),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          Text(
            'アカウント',
            style: theme.textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          AppCard(
            padding: EdgeInsets.zero,
            child: ValueListenableBuilder(
              valueListenable: SyncService.instance.user,
              builder: (context, user, _) {
                if (user == null) {
                  return ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('ログインして同期'),
                    subtitle: const Text('予定・ToDo・カレンダー・テーマを同期'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginPage(),
                        ),
                      );
                    },
                  );
                }
                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.cloud_done_outlined),
                      title: Text(user.email ?? 'ログイン中'),
                      subtitle: ValueListenableBuilder<String?>(
                        valueListenable: SyncService.instance.status,
                        builder: (context, status, _) =>
                            Text(status ?? '同期中'),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.sync),
                      title: const Text('今すぐ同期'),
                      onTap: () => SyncService.instance.pushNow(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('ログアウト'),
                      onTap: () => _signOut(context),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          Text(
            '外観',
            style: theme.textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          AppCard(
            padding: EdgeInsets.zero,

            child: Column(
              children: [
                _Option(
                  title: 'ライトモード',
                  selected:
                      LifeHubApp.themeMode.value ==
                      ThemeMode.light,
                  onTap: () => _changeTheme(
                    ThemeMode.light,
                  ),
                ),

                _Option(
                  title: 'ダークモード',
                  selected:
                      LifeHubApp.themeMode.value ==
                      ThemeMode.dark,
                  onTap: () => _changeTheme(
                    ThemeMode.dark,
                  ),
                ),

                _Option(
                  title: '端末の設定に従う',
                  selected:
                      LifeHubApp.themeMode.value ==
                      ThemeMode.system,
                  onTap: () => _changeTheme(
                    ThemeMode.system,
                  ),
                ),
              ],
            ),
          ),


          const SizedBox(height: 24),
          Text('差し色', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          AppCard(
            child: ValueListenableBuilder<Color>(
              valueListenable: LifeHubApp.accentColor,
              builder: (context, selected, _) => Column(children: [Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final c in const [
                    Color(0xFF34C759), Color(0xFF007AFF), Color(0xFF5856D6),
                    Color(0xFFAF52DE), Color(0xFFFF2D55), Color(0xFFFF3B30),
                    Color(0xFFFF9500), Color(0xFFFFCC00), Color(0xFF00C7BE),
                    Color(0xFF32ADE6), Color(0xFFA2845E), Color(0xFF8E8E93),
                  ])
                    GestureDetector(
                      onTap: () async {
                        LifeHubApp.accentColor.value = c;
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setInt('accent_color', c.toARGB32());
                      },
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: c, shape: BoxShape.circle,
                          border: Border.all(
                            color: selected == c ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                        ),
                        child: selected == c
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(children: [
                const Text('色相'),
                Expanded(child: Slider(
                  value: HSVColor.fromColor(selected).hue,
                  min: 0, max: 360,
                  activeColor: selected,
                  onChanged: (hue) async {
                    final c = HSVColor.fromAHSV(1, hue, 0.8, 0.95).toColor();
                    LifeHubApp.accentColor.value = c;
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setInt('accent_color', c.toARGB32());
                  },
                )),
              ]),
            ]),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            '背景',
            style: theme.textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          AppCard(
            padding: EdgeInsets.zero,

            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.image_outlined,
                  ),

                  title: const Text(
                    '写真を選択',
                  ),

                  subtitle: const Text(
                    '端末の写真から背景を選択',
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                  ),

                  onTap: _pickImage,
                ),

                const Divider(
                  height: 1,
                ),

                _Option(
                  title: 'グラデーション',
                  selected:
                      backgroundType ==
                      BackgroundType.gradient,
                  onTap: () {
                    onBackgroundChanged(
                      BackgroundType.gradient,
                      null,
                    );
                  },
                ),

                _Option(
                  title: 'デフォルト',
                  selected:
                      backgroundType ==
                      BackgroundType.defaultBackground,
                  onTap: () {
                    onBackgroundChanged(
                      BackgroundType.defaultBackground,
                      null,
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Center(child: Text('LifeHub $appVersion', style: TextStyle(color: Colors.grey))),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _Option({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),

      trailing: AnimatedOpacity(
        opacity: selected ? 1 : 0,

        duration: const Duration(
          milliseconds: 150,
        ),

        child: Icon(
          Icons.check,
          color: Theme.of(context)
              .colorScheme
              .primary,
        ),
      ),

      onTap: onTap,
    );
  }
}
