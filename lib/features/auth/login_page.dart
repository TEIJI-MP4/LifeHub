import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/auth/sync_service.dart';
import '../../shared/widgets/app_card.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String _messageFor(Object e) {
    if (e is FirebaseAuthException) {
      return switch (e.code) {
        'invalid-email' => 'メールアドレスの形を確認してね',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'メールアドレスかパスワードが違うみたい',
        'email-already-in-use' => 'このメールアドレスは登録済みだよ。ログインしてね',
        'weak-password' => 'パスワードは6文字以上にしてね',
        'network-request-failed' => '通信できなかったよ。接続を確認してね',
        'too-many-requests' => '試行回数が多いみたい。少し待ってね',
        _ => 'うまくいかなかったよ。もう一度試してね',
      };
    }
    return 'うまくいかなかったよ。もう一度試してね';
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'メールアドレスとパスワードを入れてね');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final sync = SyncService.instance;
    try {
      if (_register) {
        await sync.register(email, password);
      } else {
        await sync.signIn(email, password);
      }
      if (!mounted) return;
      if (await sync.remoteExists()) {
        if (!mounted) return;
        final useCloud = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('同期データが見つかったよ'),
            content: const Text(
              'クラウドに保存済みの予定・ToDo・カレンダーがあるよ。\n'
              'どちらを使う？',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('この端末のデータで上書き'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('クラウドのデータを使う'),
              ),
            ],
          ),
        );
        await sync.resolveInitial(useCloud: useCloud ?? true);
      } else {
        await sync.resolveInitial(useCloud: false);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ログインしたよ。同期を開始したよ')),
      );
    } catch (e) {
      if (mounted) setState(() => _error = _messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = '再設定メールを送るアドレスを入れてね');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await SyncService.instance.sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('パスワード再設定メールを送ったよ')),
      );
    } catch (e) {
      if (mounted) setState(() => _error = _messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // ログイン画面はAppShellの背景の外にあるため、ここで背景を持つ
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(_register ? '新規登録' : 'ログイン'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF0B1220), Color(0xFF123524)]
                : const [Color(0xFFEAF7EE), Color(0xFFF7FAF7)],
          ),
        ),
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ログインすると、予定・ToDo・カレンダー・テーマを端末間で同期できるよ。'
                  'ログインしなくても今まで通り使えるよ。',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'メールアドレス',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _busy ? null : _submit(),
                  decoration: const InputDecoration(
                    labelText: 'LifeHub専用パスワード',
                    helperText: 'Googleアカウントのパスワードとは違うものにしてね',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_register ? '登録して同期を始める' : 'ログイン'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _register = !_register;
                            _error = null;
                          }),
                  child: Text(
                    _register ? '登録済みの人はログインへ' : '初めての人は新規登録へ',
                  ),
                ),
                if (!_register)
                  TextButton(
                    onPressed: _busy ? null : _reset,
                    child: const Text('パスワードを忘れた'),
                  ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}
