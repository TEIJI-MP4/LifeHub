import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../firebase_options.dart';

/// Email/password login and per-user Firestore sync.
///
/// LifeHub stays local-first: without login everything works as before.
/// When signed in, schedules, calendar events, todos and the theme mode
/// are synced through `users/{uid}/lifehub/state`. The background photo
/// is intentionally not synced because of its size.
class SyncService {
  SyncService._();

  static final SyncService instance = SyncService._();

  static const _listKeys = ['schedules', 'calendar_events', 'todos'];
  static const _themeKey = 'theme_mode';

  final ValueNotifier<User?> user = ValueNotifier<User?>(null);
  final ValueNotifier<bool> ready = ValueNotifier<bool>(false);
  final ValueNotifier<String?> status = ValueNotifier<String?>(null);

  /// Bumped when remote data was applied, so pages can reload.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Set by the app so a synced theme can be applied immediately.
  void Function(ThemeMode mode)? onThemeChanged;

  bool _initialized = false;
  bool _applyingRemote = false;
  bool _reconcilePending = false;
  Timer? _pushTimer;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;

  DocumentReference<Map<String, dynamic>>? get _doc {
    final uid = user.value?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('lifehub')
        .doc('state');
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (_) {
      // Unsupported platform or offline setup: keep local-only mode.
      status.value = 'この端末ではログイン同期はまだ使えません';
      return;
    }
    ready.value = true;
    _authSub = FirebaseAuth.instance.authStateChanges().listen((u) {
      user.value = u;
      _docSub?.cancel();
      _docSub = null;
      if (u == null) {
        status.value = null;
        return;
      }
      if (_reconcilePending) {
        // Fresh login: wait until the user picks cloud or local data.
        return;
      }
      _startListening();
    });
  }

  void _startListening() {
    final doc = _doc;
    if (doc == null) return;
    _docSub?.cancel();
    _docSub = doc.snapshots().listen(
      (snap) async {
        if (!snap.exists) {
          await pushNow();
          return;
        }
        final data = snap.data();
        if (data == null || snap.metadata.hasPendingWrites) return;
        await _applyRemote(data);
      },
      onError: (_) {
        status.value = '同期でエラーが起きました';
      },
    );
  }

  Future<bool> remoteExists() async {
    final doc = _doc;
    if (doc == null) return false;
    final snap = await doc.get();
    return snap.exists;
  }

  /// Called after a fresh sign-in once the user chose which side wins.
  Future<void> resolveInitial({required bool useCloud}) async {
    _reconcilePending = false;
    if (useCloud) {
      final snap = await _doc?.get();
      final data = snap?.data();
      if (data != null) await _applyRemote(data);
    } else {
      await pushNow();
    }
    _startListening();
    status.value = '同期中';
  }

  Future<void> _applyRemote(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    _applyingRemote = true;
    try {
      var changed = false;
      for (final key in _listKeys) {
        final value = data[key];
        if (value is List) {
          final list = value.map((e) => e.toString()).toList();
          final current = prefs.getStringList(key);
          if (current == null || current.join('\n') != list.join('\n')) {
            await prefs.setStringList(key, list);
            changed = true;
          }
        }
      }
      final theme = data[_themeKey];
      if (theme is String && prefs.getString(_themeKey) != theme) {
        await prefs.setString(_themeKey, theme);
        onThemeChanged?.call(switch (theme) {
          'dark' => ThemeMode.dark,
          'system' => ThemeMode.system,
          _ => ThemeMode.light,
        });
        changed = true;
      }
      if (changed) revision.value++;
      status.value = '同期中';
    } finally {
      _applyingRemote = false;
    }
  }

  void pushSoon() {
    if (!ready.value || user.value == null || _applyingRemote) return;
    if (_reconcilePending) return;
    _pushTimer?.cancel();
    _pushTimer = Timer(const Duration(milliseconds: 800), pushNow);
  }

  Future<void> pushNow() async {
    final doc = _doc;
    if (doc == null || _applyingRemote) return;
    final prefs = await SharedPreferences.getInstance();
    try {
      await doc.set({
        for (final key in _listKeys) key: prefs.getStringList(key) ?? <String>[],
        _themeKey: prefs.getString(_themeKey) ?? 'light',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      status.value = '同期中';
    } catch (_) {
      status.value = '同期できませんでした。通信を確認してね';
    }
  }

  Future<void> signIn(String email, String password) async {
    _reconcilePending = true;
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (_) {
      _reconcilePending = false;
      rethrow;
    }
  }

  Future<void> register(String email, String password) async {
    _reconcilePending = true;
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (_) {
      _reconcilePending = false;
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) {
    return FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    _pushTimer?.cancel();
    await _docSub?.cancel();
    _docSub = null;
    await FirebaseAuth.instance.signOut();
  }

  Future<void> dispose() async {
    _pushTimer?.cancel();
    await _docSub?.cancel();
    await _authSub?.cancel();
  }
}
