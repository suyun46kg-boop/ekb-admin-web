import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../services/admin_api.dart';
import '../theme/jarvis_theme.dart';
import '../widgets/jarvis_widgets.dart';

const _reasonLabels = {
  'spam': 'Спам',
  'fraud': 'Мошенничество',
  'prohibited': 'Запрещённый товар',
  'offensive': 'Оскорбление',
  'other': 'Другое',
};

const _statusLabels = {
  'active': 'Активно',
  'under_review': 'Скрыто, ждёт проверки',
  'removed': 'Удалено',
};

class ModerationScreen extends StatefulWidget {
  const ModerationScreen({super.key, required this.api});

  final AdminApi api;

  @override
  State<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends State<ModerationScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _items = [];
  String? _error;
  final Set<String> _busy = {};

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
      final items = await widget.api.listReports();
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

  Future<void> _review(String listingId, String decision) async {
    final reasonController = TextEditingController();
    final remove = decision == 'removed';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(remove ? 'Удалить объявление?' : 'Вернуть объявление?'),
        content: TextField(
          controller: reasonController,
          decoration: InputDecoration(
            labelText: remove ? 'Причина (необязательно)' : 'Комментарий',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: remove
                ? FilledButton.styleFrom(
                    backgroundColor: const Color(0x33F87171),
                    foregroundColor: J.danger,
                    side: const BorderSide(color: J.danger),
                  )
                : null,
            child: Text(remove ? 'УДАЛИТЬ' : 'ВЕРНУТЬ'),
          ),
        ],
      ),
    );
    final reason = reasonController.text.trim();
    reasonController.dispose();
    if (ok != true) return;

    setState(() => _busy.add(listingId));
    try {
      await widget.api.reviewListing(
        listingId: listingId,
        decision: decision,
        reason: reason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(remove ? 'Объявление удалено' : 'Объявление возвращено')),
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy.remove(listingId));
    }
  }

  Widget _thumb(String? url) {
    if (url == null || url.isEmpty) {
      return Container(
        width: 64,
        height: 64,
        color: J.lineSoft,
        child: const Icon(Icons.image_not_supported),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      width: 64,
      height: 64,
      fit: BoxFit.cover,
      errorWidget: (context, url, error) => Container(
        width: 64,
        height: 64,
        color: J.lineSoft,
        child: const Icon(Icons.broken_image),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'under_review':
        return J.warn;
      case 'removed':
        return J.danger;
      default:
        return J.ok;
    }
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: .6)),
      ),
      child: Text(text.toUpperCase(),
          style: JText.mono(size: 9.5, color: color, spacing: 1.2)),
    );
  }

  Widget _reportTile(Map<String, dynamic> report) {
    final reason = report['reason']?.toString() ?? 'other';
    final details = report['details']?.toString();
    final reporter = report['reporter_id']?.toString() ?? '';
    final guest = reporter.startsWith('anon_') || reporter.startsWith('guest_');
    final createdAt = DateTime.tryParse(report['created_at']?.toString() ?? '');
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            guest ? Icons.person_outline : Icons.person,
            size: 16,
            color: J.muted,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              [
                _reasonLabels[reason] ?? reason,
                if (guest) 'гость',
                if (createdAt != null)
                  '${createdAt.toLocal().day.toString().padLeft(2, '0')}.'
                      '${createdAt.toLocal().month.toString().padLeft(2, '0')}',
              ].join(' · ') +
                  (details != null && details.isNotEmpty ? '\n$details' : ''),
              style: JText.mono(size: 11.5, color: J.ice),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Map<String, dynamic> item) {
    final listingId = item['listing_id']?.toString() ?? '';
    final status = item['moderation_status']?.toString() ?? 'active';
    final reports = (item['reports'] as List?)
            ?.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        [];
    final busy = _busy.contains(listingId);

    final accent = status == 'active' ? J.arcHot : _statusColor(status);
    return HoloPanel(
      margin: const EdgeInsets.only(bottom: 14),
      accent: accent,
      highlight: status == 'under_review',
      padding: const EdgeInsets.all(14),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                        style: JText.body(size: 15.5, weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          if (item['user_name'] != null) item['user_name'].toString(),
                          if (item['city'] != null) item['city'].toString(),
                          if (item['price'] != null) item['price'].toString(),
                        ].join(' · '),
                        style: JText.mono(size: 11),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _tag(_statusLabels[status] ?? status,
                              _statusColor(status)),
                          _tag('Угроз: ${item['report_count'] ?? 0}',
                              J.danger),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (item['description'] != null &&
                item['description'].toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item['description'].toString(),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: JText.body(size: 13.5, color: J.muted),
              ),
            ],
            if (item['moderation_reason'] != null) ...[
              const SizedBox(height: 6),
              Text(
                '> Решение: ${item['moderation_reason']}',
                style: JText.mono(size: 11.5, color: J.arcHot),
              ),
            ],
            if (reports.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('// ЖАЛОБЫ',
                  style: JText.mono(size: 10, color: J.danger, spacing: 2)),
              ...reports.take(5).map(_reportTile),
              if (reports.length > 5)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '… и ещё ${reports.length - 5}',
                    style: JText.mono(size: 11),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy || listingId.isEmpty || status == 'active'
                        ? null
                        : () => _review(listingId, 'active'),
                    icon: const Icon(Icons.restore),
                    label: const Text('ВЕРНУТЬ'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: busy || listingId.isEmpty || status == 'removed'
                        ? null
                        : () => _review(listingId, 'removed'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0x26F87171),
                      foregroundColor: J.danger,
                      side: const BorderSide(color: J.danger),
                    ),
                    icon: busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: J.danger,
                            ),
                          )
                        : const Icon(Icons.delete_outline),
                    label: const Text('УДАЛИТЬ'),
                  ),
                ),
              ],
            ),
          ],
      ),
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
            'Сканер угроз · ${_items.length}',
            trailing: IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: _load,
              icon: const Icon(Icons.sync_rounded, size: 20),
            ),
          ),
          if (_error != null) HoloNotice(_error!),
          if (_loading)
            const HoloLoader(label: 'СКАНИРОВАНИЕ')
          else if (_items.isEmpty && _error == null)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Column(
                children: [
                  const Icon(Icons.verified_user_outlined,
                      size: 52, color: J.ok),
                  const SizedBox(height: 12),
                  Text('УГРОЗ НЕ ОБНАРУЖЕНО',
                      style: JText.mono(size: 12, color: J.ok, spacing: 2.4)),
                  const SizedBox(height: 4),
                  Text('Все объявления в норме', style: JText.mono(size: 11)),
                ],
              ),
            )
          else
            ..._items.map(_card),
        ],
      ),
    );
  }
}
