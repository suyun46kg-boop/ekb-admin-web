import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../services/admin_api.dart';
import '../theme/jarvis_theme.dart';
import '../widgets/jarvis_widgets.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _saving = false;
  String? _error;

  static const _boot = [
    '> Инициализация ядра ............ OK',
    '> Канал ekbkyrgyz.site .......... OK',
    '> Протокол безопасности ......... OK',
    '> Ожидание кода доступа',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _controller.text.trim();
    if (key.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() => _error = 'Введите код доступа');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await AdminApi(key).verifyAndFetchStats();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kAdminKeyPref, key);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 700),
          pageBuilder: (_, _, _) => HomeShell(adminKey: key),
          transitionsBuilder: (_, a, _, child) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 1.06, end: 1.0).animate(
                CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _error = e is AdminApiException && e.statusCode == 401
            ? 'ДОСТУП ЗАПРЕЩЁН · неверный код'
            : '$e';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return HoloBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned(
                top: 70,
                right: 10,
                child: DataStream(height: 260, seed: 3),
              ),
              const Positioned(
                bottom: 40,
                left: 8,
                child: DataStream(height: 200, seed: 11),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24,
                      vertical: 20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const BootIn(
                          child: Center(child: HoloProjector(size: 130)),
                        ),
                        const SizedBox(height: 10),
                        BootIn(
                          delay: const Duration(milliseconds: 250),
                          child: Text(
                            'J.A.R.V.I.S.',
                            textAlign: TextAlign.center,
                            style: JText.display(size: 30, spacing: 8,
                                    weight: FontWeight.w900)
                                .copyWith(color: J.arcHot,
                                    shadows: JText.glow),
                          ),
                        ),
                        const SizedBox(height: 6),
                        BootIn(
                          delay: const Duration(milliseconds: 400),
                          child: Text(
                            'EKB KYRGYZDAR · ADMIN INTERFACE',
                            textAlign: TextAlign.center,
                            style: JText.mono(size: 10.5, spacing: 2.4),
                          ),
                        ),
                        const SizedBox(height: 22),
                        BootIn(
                          delay: const Duration(milliseconds: 550),
                          child: HoloPanel(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < _boot.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 2),
                                    child: TypewriterText(
                                      _boot[i],
                                      delay: Duration(
                                          milliseconds: 700 + i * 650),
                                      charDuration:
                                          const Duration(milliseconds: 14),
                                      keepCursor: i == _boot.length - 1,
                                      style: JText.mono(
                                        size: 11.5,
                                        color: i == _boot.length - 1
                                            ? J.arcHot
                                            : J.muted,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        BootIn(
                          delay: const Duration(milliseconds: 3200),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _controller,
                                obscureText: _obscure,
                                enabled: !_saving,
                                style: JText.mono(size: 14, color: J.ice,
                                    spacing: 2),
                                decoration: InputDecoration(
                                  labelText: 'Код доступа',
                                  prefixIcon:
                                      const Icon(Icons.fingerprint_rounded),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                onSubmitted: (_) => _save(),
                              ),
                              const SizedBox(height: 12),
                              if (_error != null)
                                HoloNotice(_error!,
                                    icon: Icons.gpp_bad_outlined),
                              FilledButton.icon(
                                onPressed: _saving ? null : _save,
                                icon: _saving
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : const Icon(Icons.lock_open_rounded,
                                        size: 18),
                                label: Text(_saving
                                    ? 'ПРОВЕРКА ДОСТУПА…'
                                    : 'АВТОРИЗАЦИЯ'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
