import 'package:flutter/material.dart';

import '../services/admin_api.dart';
import '../theme/jarvis_theme.dart';
import '../widgets/jarvis_widgets.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.api});

  final AdminApi api;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _loading = true;
  String? _error;
  AdminStats? _stats;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final stats = await widget.api.fetchStats();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Доброй ночи, сэр';
    if (h < 12) return 'Доброе утро, сэр';
    if (h < 18) return 'Добрый день, сэр';
    if (h < 23) return 'Добрый вечер, сэр';
    return 'Доброй ночи, сэр';
  }

  String _fmt(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _stats == null) {
      return const HoloLoader(label: 'АНАЛИЗ АУДИТОРИИ');
    }

    if (_error != null && _stats == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HoloNotice('СБОЙ СВЯЗИ · $_error'),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('ПОВТОРИТЬ'),
              ),
            ],
          ),
        ),
      );
    }

    final stats = _stats!;
    final categories = [...stats.byCategory]
      ..sort((a, b) => b.subscribers.compareTo(a.subscribers));
    final maxSubs = categories.isEmpty
        ? 1
        : categories.first.subscribers.clamp(1, 1 << 30);
    final tokens = stats.tokens == 0 ? 1 : stats.tokens;
    final healthy = stats.tokens > 0;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          Stack(
            children: [
              const Positioned(
                right: -6,
                top: 0,
                child: DataStream(height: 230),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BootIn(
                    child: Text(
                      _greeting().toUpperCase(),
                      style: JText.mono(size: 11, color: J.arcHot,
                          spacing: 3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  BootIn(
                    delay: const Duration(milliseconds: 120),
                    child: Text(
                      healthy ? 'Все системы\nв норме' : 'Ожидаю\nустройства',
                      style: JText.heading(
                        size: 30,
                        weight: FontWeight.w300,
                        spacing: .6,
                        shadows: JText.glow,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TypewriterText(
                    'Анализ аудитории завершён · ${stats.tokens} устройств',
                    delay: const Duration(milliseconds: 450),
                    style: JText.mono(size: 11.5, color: J.muted),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: BootIn(
                      delay: const Duration(milliseconds: 250),
                      child: HoloProjector(
                        size: 120,
                        label: '${stats.tokens}',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          BootIn(
            delay: const Duration(milliseconds: 380),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                HoloGauge(
                  value: '${stats.withSubscriptions}',
                  progress: stats.withSubscriptions / tokens,
                  label: 'подписаны',
                ),
                HoloGauge(
                  value: '${stats.android}',
                  progress: stats.android / tokens,
                  label: 'android',
                ),
                HoloGauge(
                  value: '${stats.ios}',
                  progress: stats.ios / tokens,
                  label: 'ios',
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          BootIn(
            delay: const Duration(milliseconds: 500),
            child: HoloSectionTitle(
              'Подписчики по категориям',
              trailing: IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _load,
                icon: const Icon(Icons.sync_rounded, size: 20),
              ),
            ),
          ),
          BootIn(
            delay: const Duration(milliseconds: 600),
            child: HoloPanel(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: categories.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text('Нет данных о подписках',
                          style: JText.mono()),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < categories.length; i++)
                          HoloBar(
                            label: categories[i].name,
                            caption: 'ID ${categories[i].id}',
                            value: '${categories[i].subscribers}',
                            ratio: categories[i].subscribers / maxSubs,
                            delay: Duration(milliseconds: i * 90),
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 22),
          BootIn(
            delay: const Duration(milliseconds: 700),
            child: const HoloSectionTitle('Журнал событий'),
          ),
          BootIn(
            delay: const Duration(milliseconds: 780),
            child: HoloPanel(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: stats.recentBroadcasts.isEmpty
                  ? Text('> Рассылок пока не было', style: JText.mono())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in stats.recentBroadcasts.take(10))
                          _LogLine(
                            time: () {
                              final dt = DateTime.tryParse(
                                      item['created_at']?.toString() ?? '')
                                  ?.toLocal();
                              return dt == null ? '--.-- --:--' : _fmt(dt);
                            }(),
                            title: item['title']?.toString() ?? '',
                            sent: '${item['sent_count'] ?? 0}',
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogLine extends StatelessWidget {
  const _LogLine({
    required this.time,
    required this.title,
    required this.sent,
  });

  final String time;
  final String title;
  final String sent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '[$time] ', style: JText.mono(size: 11.5,
                color: J.arcHot)),
            TextSpan(text: '«$title» ', style: JText.mono(size: 11.5,
                color: J.ice)),
            TextSpan(text: '→ $sent устр.', style: JText.mono(size: 11.5)),
          ],
        ),
      ),
    );
  }
}
