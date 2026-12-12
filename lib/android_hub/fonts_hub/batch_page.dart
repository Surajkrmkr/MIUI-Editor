import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../hub_ui.dart';
import 'api.dart';
import 'fonts_module.dart';

/// One day's batch: full preview sheet, stats, and every font with its price, tags and upload status.
class BatchPage extends StatefulWidget {
  const BatchPage({super.key, required this.batch, required this.adminKey});
  final FontBatch batch;
  final String adminKey;
  @override
  State<BatchPage> createState() => _BatchPageState();
}

class _BatchPageState extends State<BatchPage> {
  FontBatch? _full;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final b = await fetchBatch(widget.adminKey, widget.batch.id);
      if (mounted) setState(() => (_full = b, _error = null));
    } catch (e) {
      if (mounted) setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    }
  }

  void _zoom(String url) => Navigator.of(context).push(MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
          body: Center(child: InteractiveViewer(maxScale: 5, child: Image.network(url, headers: mediaHeaders(widget.adminKey)))),
        ),
      ));

  @override
  Widget build(BuildContext context) {
    final b = _full ?? widget.batch;
    final items = _full?.items ?? const <FontItem>[];
    final muted = AppColors.mutedOf(context);
    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      appBar: AppBar(title: Text(b.title), backgroundColor: AppColors.bgOf(context), surfaceTintColor: Colors.transparent),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
          GestureDetector(
            onTap: () => _zoom(mediaUrl(b.id, 'sheet')),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(mediaUrl(b.id, 'sheet'), headers: mediaHeaders(widget.adminKey), fit: BoxFit.fitWidth,
                  errorBuilder: (_, __, ___) => SizedBox(height: 120, child: Center(child: Icon(Icons.image_not_supported_outlined, color: muted)))),
            ),
          ),
          const SizedBox(height: 6),
          const Caption('Tap the preview to zoom'),
          const SizedBox(height: 14),
          Wrap(spacing: 6, runSpacing: 6, children: [
            TagPill(niceDate(b.date), muted),
            TagPill(b.language, fontsColor),
            if (b.festival) TagPill(b.event ?? 'Festival', const Color(0xFFF79009)),
            TagPill('${b.uploaded}/${b.count} uploaded', const Color(0xFF12B76A)),
            if (b.failed > 0) TagPill('${b.failed} failed', const Color(0xFFF04438)),
          ]),
          const SectionTitle('Fonts'),
          if (_error != null)
            HubStatus(icon: Icons.cloud_off_rounded, title: 'Could not load fonts', subtitle: _error, actionLabel: 'Retry', onAction: _load)
          else if (_full == null)
            const HubStatus(loading: true)
          else
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: .92,
              children: [for (final f in items) _FontCard(font: f, batch: b.id, adminKey: widget.adminKey)],
            ),
        ]),
      ),
    );
  }
}

class _FontCard extends StatelessWidget {
  const _FontCard({required this.font, required this.batch, required this.adminKey});
  final FontItem font;
  final String batch, adminKey;

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context), muted = AppColors.mutedOf(context);
    return Panel(
      padding: EdgeInsets.zero,
      onTap: () => _detail(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: ColoredBox(
            color: Colors.white,
            child: SizedBox.expand(
              child: Image.network(mediaUrl(batch, 'font', id: font.id), headers: mediaHeaders(adminKey), fit: BoxFit.cover, alignment: Alignment.topLeft,
                  errorBuilder: (_, __, ___) => Center(child: Text(font.family, style: const TextStyle(color: Colors.black54)))),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(font.family, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: text)),
            const SizedBox(height: 6),
            Row(children: [
              TagPill(priceLabel(font.price), fontsColor),
              const SizedBox(width: 6),
              Expanded(child: Text(font.category, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: muted))),
              Icon(font.isUp ? Icons.check_circle_rounded : (font.status == 'failed' ? Icons.error_rounded : Icons.schedule_rounded), size: 17, color: statusColor(font.status)),
            ]),
          ]),
        ),
      ]),
    );
  }

  void _detail(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cardOf(context),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: ColoredBox(
                  color: Colors.white,
                  child: Image.network(mediaUrl(batch, 'font', id: font.id), headers: mediaHeaders(adminKey), width: double.infinity, fit: BoxFit.fitWidth,
                      errorBuilder: (_, __, ___) => const SizedBox(height: 60)),
                ),
              ),
              const SizedBox(height: 14),
              Text(font.family, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textOf(context))),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                TagPill(priceLabel(font.price), fontsColor),
                TagPill(font.status, statusColor(font.status)),
                TagPill(font.language, AppColors.mutedOf(context)),
                for (final t in font.tags) TagPill(t, AppColors.mutedOf(context)),
              ]),
              if (font.error != null) ...[const SizedBox(height: 10), Text(font.error!, style: const TextStyle(color: Color(0xFFF04438), fontSize: 12.5))],
              const SizedBox(height: 12),
              Text(font.caption, style: TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textOf(context))),
              const SizedBox(height: 8),
              Caption('Base: ${font.base}'),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: font.caption));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Description copied')));
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy description'),
              ),
            ]),
          ),
        ),
      );
}
