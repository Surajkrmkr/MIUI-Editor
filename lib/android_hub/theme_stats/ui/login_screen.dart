import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/app_theme.dart';
import '../data/api/xiaomi_api.dart';
import '../data/stats_db.dart';
import '../state/providers.dart';

/// Android's WebView cookie store (see MainActivity), which also returns the
/// HttpOnly session cookies set during Xiaomi login.
abstract final class WebCookies {
  static const _ch = MethodChannel('theme_stats/cookies');

  static Future<void> clear() => _ch.invokeMethod('clear');

  static Future<List<(String, String)>> get(Uri url) async {
    await _ch.invokeMethod('flush');
    final raw = await _ch.invokeMethod<String>('get', {'url': url.toString()});
    if (raw == null || raw.isEmpty) return [];
    return [
      for (final part in raw.split(';'))
        if (part.trim().indexOf('=') case final i when i > 0)
          (part.trim().substring(0, i), part.trim().substring(i + 1)),
    ];
  }
}

/// Signs a designer account in through Xiaomi's own login page and stores its
/// session. Pass [profile] to re-authenticate an existing account.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.profile});
  final Profile? profile;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static final _cookieUrls = [
    Uri.parse(XiaomiApi.host),
    Uri.parse('https://account.xiaomi.com'),
  ];

  WebViewController? _web;
  int _progress = 0;
  bool _checking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  /// Fresh cookie state so the next account doesn't inherit the previous one.
  Future<void> _prepare() async {
    try {
      await WebCookies.clear();
      final r = await Dio(BaseOptions(validateStatus: (_) => true))
          .get<dynamic>('${XiaomiApi.host}/v1/designers');
      final url = r.data is Map ? (r.data as Map)['loginUrl'] as String? : null;
      final c = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.white)
        ..setNavigationDelegate(NavigationDelegate(
          onProgress: (p) => mounted ? setState(() => _progress = p) : null,
          onPageFinished: _maybeFinish,
          onUrlChange: (c) => _maybeFinish(c.url),
        ));
      await c.clearCache();
      await c.loadRequest(Uri.parse(url ?? XiaomiApi.host));
      if (mounted) setState(() => _web = c);
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not reach Xiaomi: $e');
    }
  }

  Future<void> _maybeFinish(String? url) async {
    if (_checking || url == null) return;
    if (Uri.tryParse(url)?.host != Uri.parse(XiaomiApi.host).host) return;
    _checking = true;
    try {
      final captured = {for (final u in _cookieUrls) u: await WebCookies.get(u)};
      final sessions = ref.read(sessionsProvider);
      final db = ref.read(dbProvider);
      final tempId = widget.profile?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}';
      await sessions.saveFromWebView(tempId, captured);
      final info = await XiaomiApi(sessions.jar(tempId)).designer();

      final existing = (await db.profiles())
          .where((p) => info.id.isNotEmpty && p.designerId == info.id)
          .firstOrNull;
      var id = tempId;
      if (existing != null && existing.id != tempId) {
        await sessions.saveFromWebView(existing.id, captured);
        await sessions.delete(tempId);
        id = existing.id;
      }
      final count = (await db.profiles()).length;
      final keep = existing ?? widget.profile;
      await db.upsertProfile(Profile(
        id: id,
        name: keep?.name ?? (info.name.isNotEmpty ? info.name : 'Account ${count + 1}'),
        designerId: info.id,
        avatar: info.avatar.isNotEmpty ? info.avatar : keep?.avatar ?? '',
      ));
      await WebCookies.clear();
      ref.read(dataVersionProvider.notifier).bump();
      if (mounted) Navigator.of(context).pop(id);
    } on AuthExpired {
      _checking = false; // still mid-login; wait for the next page
    } catch (e) {
      _checking = false;
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile == null ? 'Add designer account' : 'Sign in · ${widget.profile!.name}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: _progress < 100
              ? LinearProgressIndicator(
                  value: _progress == 0 ? null : _progress / 100,
                  minHeight: 3,
                  color: AppColors.orange,
                )
              : const SizedBox(height: 3),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.up),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This is Xiaomi\'s official login page. Your password goes only to Xiaomi; '
                    'the app keeps just the session, encrypted on this phone.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(_error!, style: const TextStyle(color: AppColors.down)),
            ),
          Expanded(
            child: _web == null
                ? const Center(child: CircularProgressIndicator())
                : WebViewWidget(controller: _web!),
          ),
        ],
      ),
    );
  }
}
