import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../services/admin_api.dart';
import '../theme/jarvis_theme.dart';
import '../widgets/jarvis_widgets.dart';
import 'carousel_screen.dart';
import 'login_screen.dart';
import 'moderation_screen.dart';
import 'push_screen.dart';
import 'recommendations_screen.dart';
import 'stats_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.adminKey});

  final String adminKey;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late final AdminApi _api = AdminApi(widget.adminKey);

  static const _items = [
    HoloNavItem(Icons.blur_circular_rounded, 'Ядро'),
    HoloNavItem(Icons.cell_tower_rounded, 'Push'),
    HoloNavItem(Icons.view_carousel_outlined, 'Слайды'),
    HoloNavItem(Icons.auto_awesome_outlined, 'Топ'),
    HoloNavItem(Icons.shield_outlined, 'Жалобы'),
  ];

  static const _codes = [
    'CORE · ОБЗОР СИСТЕМ',
    'BROADCAST · РАССЫЛКИ',
    'MEDIA · КАРУСЕЛЬ',
    'FEATURED · РЕКОМЕНДАЦИИ',
    'SECURITY · МОДЕРАЦИЯ',
  ];

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Завершить сеанс?'),
        content: const Text('Код доступа будет удалён с устройства.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ОТМЕНА'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ОТКЛЮЧИТЬ'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kAdminKeyPref);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      StatsScreen(api: _api),
      PushScreen(api: _api),
      CarouselScreen(api: _api),
      RecommendationsScreen(api: _api),
      ModerationScreen(api: _api),
    ];

    return HoloBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _TopBar(code: _codes[_index], onLogout: _logout),
              Expanded(
                child: Stack(
                  children: [
                    IndexedStack(index: _index, children: pages),
                    Positioned.fill(child: ScanFlash(trigger: _index)),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: HoloNavBar(
          items: _items,
          index: _index,
          onSelect: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.code, required this.onLogout});

  final String code;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 6, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: J.lineSoft)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x66020A18), Color(0x00020A18)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'J.A.R.V.I.S.',
                  style: JText.display(size: 15, spacing: 4.5,
                          weight: FontWeight.w900)
                      .copyWith(color: J.arcHot, shadows: JText.glow),
                ),
                const SizedBox(height: 3),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: TypewriterText(
                    '// $code',
                    key: ValueKey(code),
                    keepCursor: false,
                    charDuration: const Duration(milliseconds: 22),
                    style: JText.mono(size: 10, spacing: 1.6),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PulseDot(size: 6),
                  const SizedBox(width: 4),
                  Text('LINK',
                      style: JText.mono(size: 10, color: J.ok, spacing: 2)),
                ],
              ),
              LiveClock(style: JText.mono(size: 10.5, color: J.ice,
                  spacing: 1.4)),
            ],
          ),
          IconButton(
            tooltip: 'Завершить сеанс',
            onPressed: onLogout,
            icon: const Icon(Icons.power_settings_new_rounded),
          ),
        ],
      ),
    );
  }
}
