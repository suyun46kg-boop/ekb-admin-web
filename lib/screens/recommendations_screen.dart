import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../services/admin_api.dart';
import '../theme/jarvis_theme.dart';
import '../widgets/jarvis_widgets.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key, required this.api});

  final AdminApi api;

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final _search = TextEditingController();
  final _sortOrder = TextEditingController(text: '0');
  bool _loading = true;
  bool _searching = false;
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _results = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.api.listRecommendations();
      if (!mounted) return;
      setState(() {
        _items = items;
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

  Future<void> _add(String listingId) async {
    final order = int.tryParse(_sortOrder.text.trim()) ?? 0;
    try {
      await widget.api.addRecommendation(
        listingId: listingId,
        sortOrder: order,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавлено в рекомендации')),
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить рекомендацию?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await widget.api.deleteRecommendation(id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget _thumb(String? url) {
    if (url == null || url.isEmpty) {
      return Container(
        width: 56,
        height: 56,
        color: J.lineSoft,
        child: const Icon(Icons.image_not_supported),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      errorWidget: (context, url, error) => Container(
        width: 56,
        height: 56,
        color: J.lineSoft,
        child: const Icon(Icons.broken_image),
      ),
    );
  }

  Widget _rankBadge(int rank) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: J.arcHot),
        color: const Color(0x2238BDF8),
        boxShadow: const [BoxShadow(color: Color(0x557DD3FC), blurRadius: 10)],
      ),
      child: Text('$rank',
          style: JText.display(size: 12, spacing: 0, color: J.ice)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          HoloSectionTitle(
            'В эфире · ${_items.length}',
            trailing: IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: _load,
              icon: const Icon(Icons.sync_rounded, size: 20),
            ),
          ),
          if (_error != null) HoloNotice(_error!),
          if (_loading)
            const HoloLoader(label: 'ЗАГРУЗКА ТОПА', size: 48)
          else if (_items.isEmpty)
            Text('> Рекомендаций нет — добавьте ниже', style: JText.mono())
          else
            for (var i = 0; i < _items.length; i++)
              Builder(builder: (context) {
                final item = _items[i];
                final id = item['id']?.toString() ?? '';
                return HoloPanel(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.fromLTRB(10, 10, 2, 10),
                  highlight: i == 0,
                  child: Row(
                    children: [
                      _rankBadge(i + 1),
                      const SizedBox(width: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _thumb(item['img']?.toString()),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title']?.toString() ?? 'Без названия',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: JText.body(size: 14.5,
                                  weight: FontWeight.w500),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ORDER ${item['sort_order'] ?? 0}'
                              '${item['price'] != null ? ' · ${item['price']}' : ''}',
                              style: JText.mono(size: 10.5),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: J.danger),
                        onPressed: id.isEmpty ? null : () => _delete(id),
                      ),
                    ],
                  ),
                );
              }),
          const SizedBox(height: 24),
          const HoloSectionTitle('Добавить в топ'),
          TextField(
            controller: _sortOrder,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Порядок (sort_order)',
              prefixIcon: Icon(Icons.format_list_numbered_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  decoration: const InputDecoration(
                    labelText: 'Поиск по названию',
                    prefixIcon: Icon(Icons.radar_rounded),
                  ),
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
          const SizedBox(height: 12),
          ..._results.map((item) {
            final listingId = item['id']?.toString() ?? '';
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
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
                  icon: const Icon(Icons.add_circle_outline_rounded,
                      color: J.arcHot),
                  onPressed:
                      listingId.isEmpty ? null : () => _add(listingId),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
