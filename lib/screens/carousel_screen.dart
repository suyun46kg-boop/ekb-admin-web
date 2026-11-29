import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/admin_api.dart';
import '../theme/jarvis_theme.dart';
import '../widgets/jarvis_widgets.dart';

class CarouselScreen extends StatefulWidget {
  const CarouselScreen({super.key, required this.api});

  final AdminApi api;

  @override
  State<CarouselScreen> createState() => _CarouselScreenState();
}

class _CarouselScreenState extends State<CarouselScreen> {
  final _links = TextEditingController();
  final _picker = ImagePicker();
  Uint8List? _pickedBytes;
  String _pickedContentType = 'image/jpeg';
  bool _loading = true;
  bool _adding = false;
  List<Map<String, dynamic>> _items = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _links.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.api.listCarousel();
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

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final mime = file.mimeType ??
          (file.path.toLowerCase().endsWith('.png')
              ? 'image/png'
              : file.path.toLowerCase().endsWith('.webp')
                  ? 'image/webp'
                  : 'image/jpeg');
      setState(() {
        _pickedBytes = bytes;
        _pickedContentType = mime;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось выбрать фото: $e')),
      );
    }
  }

  Future<void> _add() async {
    if (_pickedBytes == null || _pickedBytes!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите фото с телефона')),
      );
      return;
    }
    setState(() => _adding = true);
    try {
      await widget.api.addCarousel(
        imageBytes: _pickedBytes!,
        contentType: _pickedContentType,
        links: _links.text.trim(),
      );
      _links.clear();
      setState(() => _pickedBytes = null);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Слайд добавлен')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _delete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить слайд?'),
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
      await widget.api.deleteCarousel(id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          const HoloSectionTitle('Новый слайд'),
          if (_pickedBytes != null)
            HoloPanel(
              highlight: true,
              padding: const EdgeInsets.all(6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(
                  _pickedBytes!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            HoloPanel(
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_photo_alternate_outlined,
                        size: 34, color: J.arcHot),
                    const SizedBox(height: 8),
                    BlinkingText(
                      'ОЖИДАНИЕ ИЗОБРАЖЕНИЯ',
                      style: JText.mono(size: 11, spacing: 2,
                          color: J.arcHot),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _adding ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Галерея'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _adding ? null : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Камера'),
                ),
              ),
            ],
          ),
          if (_pickedBytes != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _adding
                  ? null
                  : () => setState(() => _pickedBytes = null),
              icon: const Icon(Icons.close),
              label: const Text('Убрать фото'),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _links,
            decoration: const InputDecoration(
              labelText: 'Ссылка при нажатии',
              prefixIcon: Icon(Icons.link_rounded),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _adding ? null : _add,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0x4038BDF8),
            ),
            icon: _adding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_rounded),
            label: Text(_adding ? 'ЗАГРУЗКА В ЯДРО…' : 'ОПУБЛИКОВАТЬ СЛАЙД'),
          ),
          const SizedBox(height: 28),
          HoloSectionTitle(
            'Активные слайды · ${_items.length}',
            trailing: IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: _load,
              icon: const Icon(Icons.sync_rounded, size: 20),
            ),
          ),
          if (_error != null) HoloNotice(_error!),
          if (_loading)
            const HoloLoader(label: 'ЗАГРУЗКА МЕДИА', size: 48)
          else if (_items.isEmpty)
            Text('> Карусель пуста', style: JText.mono())
          else
            ..._items.map((item) {
              final id = item['id'] as int? ?? int.tryParse('${item['id']}');
              final imageUrl = item['images']?.toString() ?? '';
              final link = item['links']?.toString() ?? '';
              return HoloPanel(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          children: [
                            CachedNetworkImage(
                              imageUrl: imageUrl,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => Container(
                                height: 150,
                                color: J.lineSoft,
                                alignment: Alignment.center,
                                child: const Icon(Icons.broken_image),
                              ),
                            ),
                            Positioned(
                              left: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xCC020A18),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: J.line),
                                ),
                                child: Text('SLIDE #$id',
                                    style: JText.mono(size: 10,
                                        color: J.arcHot, spacing: 1.6)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 0, 0),
                      child: Row(
                        children: [
                          const Icon(Icons.link_rounded, size: 16,
                              color: J.muted),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              link.isEmpty ? 'без ссылки' : link,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: JText.mono(size: 11.5),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: J.danger),
                            onPressed: id == null ? null : () => _delete(id),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
