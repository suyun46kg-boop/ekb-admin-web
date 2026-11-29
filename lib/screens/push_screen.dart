import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../services/admin_api.dart';
import '../theme/jarvis_theme.dart';
import '../widgets/jarvis_widgets.dart';

class PushScreen extends StatefulWidget {
  const PushScreen({super.key, required this.api});

  final AdminApi api;

  @override
  State<PushScreen> createState() => _PushScreenState();
}

class _PushScreenState extends State<PushScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _imageUrl = TextEditingController();
  final _linkRoute = TextEditingController(text: '/');
  final _search = TextEditingController();
  String _type = 'news';
  /// null = everyone, otherwise category id.
  int? _categoryId = 3;
  bool _sending = false;
  bool _loadingHistory = true;
  bool _searching = false;
  List<Map<String, dynamic>> _history = [];
  List<Map<String, dynamic>> _results = [];
  Map<String, dynamic>? _selectedListing;
  String? _error;
  AdminStats? _stats;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([_loadHistory(), _loadStats()]);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _imageUrl.dispose();
    _linkRoute.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    try {
      final stats = await widget.api.fetchStats();
      if (!mounted) return;
      setState(() => _stats = stats);
    } catch (_) {
      // Stats are optional on this screen.
    }
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loadingHistory = true;
      _error = null;
    });
    try {
      final items = await widget.api.listBroadcasts();
      if (!mounted) return;
      setState(() {
        _history = items;
        _loadingHistory = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loadingHistory = false;
      });
    }
  }

  int _subscribersFor(int? categoryId) {
    final stats = _stats;
    if (stats == null) return -1;
    if (categoryId == null) return stats.tokens;
    final match = stats.byCategory.where((c) => c.id == categoryId);
    return match.isEmpty ? 0 : match.first.subscribers;
  }

  Future<void> _doSearch() async {
    setState(() => _searching = true);
    try {
      final items = await widget.api.searchListings(_search.text.trim());
      if (!mounted) return;
      setState(() => _results = items);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _selectListing(Map<String, dynamic> item) {
    final id = item['id']?.toString() ?? '';
    if (id.isEmpty) return;
    final title = item['title']?.toString() ?? '';
    final img = item['img']?.toString() ?? '';
    setState(() {
      _selectedListing = item;
      _results = [];
      _linkRoute.text = '/pagpage?idproductpage=$id';
      if (img.isNotEmpty) _imageUrl.text = img;
      if (_title.text.trim().isEmpty && title.isNotEmpty) {
        _title.text = title;
      }
      if (_body.text.trim().isEmpty && title.isNotEmpty) {
        _body.text = 'Смотрите объявление: $title';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Товар выбран · переход на объявление')),
    );
  }

  void _clearSelectedListing() {
    setState(() {
      _selectedListing = null;
      _linkRoute.text = '/';
      _imageUrl.clear();
    });
  }

  Widget _thumb(String? url) {
    if (url == null || url.isEmpty) {
      return Container(
        width: 48,
        height: 48,
        color: J.lineSoft,
        child: const Icon(Icons.image_not_supported, size: 20),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      width: 48,
      height: 48,
      fit: BoxFit.cover,
      errorWidget: (context, url, error) => Container(
        width: 48,
        height: 48,
        color: J.lineSoft,
        child: const Icon(Icons.broken_image, size: 20),
      ),
    );
  }

  Future<void> _send() async {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните заголовок и текст')),
      );
      return;
    }

    final audience = _categoryId == null
        ? 'всем устройствам'
        : 'подписчикам «${kPushCategories.firstWhere((c) => c.id == _categoryId).name}»';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Отправить пуш?'),
        content: Text('«$title»\n\nПолучатели: $audience'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Отправить'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _sending = true);
    try {
      final result = await widget.api.sendBroadcast(
        title: title,
        body: body,
        type: _type,
        imageUrl: _imageUrl.text.trim(),
        linkRoute: _linkRoute.text.trim(),
        categoryId: _categoryId,
      );
      if (!mounted) return;
      final sent = result['sent_count'];
      final total = result['total_tokens'];
      final dead = result['removed_dead_tokens'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Отправлено: $sent из $total'
            '${dead != null && dead != 0 ? ' · удалено мёртвых: $dead' : ''}',
          ),
        ),
      );
      _title.clear();
      _body.clear();
      _imageUrl.clear();
      _search.clear();
      _linkRoute.text = '/';
      setState(() {
        _selectedListing = null;
        _results = [];
      });
      await Future.wait([_loadHistory(), _loadStats()]);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
      );

  @override
  Widget build(BuildContext context) {
    final reach = _subscribersFor(_categoryId);

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([_loadHistory(), _loadStats()]);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          const HoloSectionTitle('Новая рассылка'),
          const SizedBox(height: 4),
          TextField(
            controller: _title,
            decoration: _dec('Заголовок'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _body,
            maxLines: 3,
            decoration: _dec('Текст'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: _dec('Тип'),
            items: const [
              DropdownMenuItem(value: 'news', child: Text('Новость')),
              DropdownMenuItem(value: 'promo', child: Text('Промо')),
            ],
            onChanged: (v) => setState(() => _type = v ?? 'news'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            initialValue: _categoryId,
            decoration: _dec('Кому'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Все устройства'),
              ),
              ...kPushCategories.map(
                (c) => DropdownMenuItem<int?>(
                  value: c.id,
                  child: Text('${c.name} (id ${c.id})'),
                ),
              ),
            ],
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          if (reach >= 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                PulseDot(size: 5, color: reach == 0 ? J.warn : J.ok),
                const SizedBox(width: 4),
                Text(
                  reach == 0
                      ? 'НЕТ ПОЛУЧАТЕЛЕЙ ПО ЭТОМУ ФИЛЬТРУ'
                      : 'ОХВАТ ≈ $reach УСТРОЙСТВ',
                  style: JText.mono(
                    size: 11,
                    spacing: 1.4,
                    color: reach == 0 ? J.warn : J.ok,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          const HoloSectionTitle('Цель перехода'),
          Text(
            'Найдите объявление — пуш откроет его страницу',
            style: JText.mono(size: 11.5),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  decoration: _dec('Поиск по названию'),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _doSearch(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _searching ? null : _doSearch,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                child: _searching
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
              ),
            ],
          ),
          if (_selectedListing != null) ...[
            const SizedBox(height: 10),
            Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(kBrandBlue)),
              ),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _thumb(_selectedListing!['img']?.toString()),
                ),
                title: Text(
                  _selectedListing!['title']?.toString() ?? 'Товар',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  _linkRoute.text,
                  style: const TextStyle(fontSize: 12, color: Color(kMuted)),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _clearSelectedListing,
                  tooltip: 'Сбросить товар',
                ),
              ),
            ),
          ],
          if (_results.isNotEmpty) ...[
            const SizedBox(height: 10),
            ..._results.map((item) {
              final listingId = item['id']?.toString() ?? '';
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(kLine)),
                ),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _thumb(item['img']?.toString()),
                  ),
                  title: Text(item['title']?.toString() ?? ''),
                  subtitle: Text(
                    [
                      if (item['city'] != null) item['city'].toString(),
                      if (item['price'] != null) item['price'].toString(),
                    ].join(' · '),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.check_circle,
                        color: Color(kBrandBlue)),
                    onPressed:
                        listingId.isEmpty ? null : () => _selectListing(item),
                  ),
                  onTap: listingId.isEmpty ? null : () => _selectListing(item),
                ),
              );
            }),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _imageUrl,
            decoration: _dec('URL картинки', hint: 'необязательно'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _linkRoute,
            decoration: _dec(
              'Куда вести',
              hint: '/pagpage?… или https://example.com',
            ),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 6),
          Text(
            'Route в приложении или внешний URL (https://…)',
            style: JText.mono(size: 11),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Главная'),
                onPressed: () {
                  setState(() {
                    _selectedListing = null;
                    _linkRoute.text = '/';
                  });
                },
              ),
              ActionChip(
                label: const Text('Квартиры'),
                onPressed: () {
                  setState(() {
                    _selectedListing = null;
                    _linkRoute.text = '/tovarypocategoy?paramcatid=3';
                    _categoryId = 3;
                  });
                },
              ),
              ActionChip(
                label: const Text('Внешний URL'),
                onPressed: () {
                  setState(() {
                    _selectedListing = null;
                    if (!_linkRoute.text.startsWith('http')) {
                      _linkRoute.text = 'https://';
                    }
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _sending ? null : _send,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0x4038BDF8),
            ),
            icon: _sending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cell_tower_rounded),
            label: Text(_sending ? 'ПЕРЕДАЧА СИГНАЛА…' : 'ЗАПУСТИТЬ РАССЫЛКУ'),
          ),
          const SizedBox(height: 28),
          HoloSectionTitle(
            'Журнал рассылок',
            trailing: IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: _loadHistory,
              icon: const Icon(Icons.sync_rounded, size: 20),
            ),
          ),
          if (_error != null) HoloNotice(_error!),
          if (_loadingHistory)
            const HoloLoader(label: 'ЗАГРУЗКА ЖУРНАЛА', size: 48)
          else if (_history.isEmpty)
            Text('> Рассылок пока не было', style: JText.mono())
          else
            ..._history.map((item) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(kLine)),
                ),
                child: ListTile(
                  title: Text(
                    item['title']?.toString() ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${item['body'] ?? ''}\n'
                    'отправлено: ${item['sent_count'] ?? 0} · '
                    '${item['type'] ?? 'news'}',
                  ),
                  isThreeLine: true,
                ),
              );
            }),
        ],
      ),
    );
  }
}
