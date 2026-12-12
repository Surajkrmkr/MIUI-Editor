import 'package:flutter/material.dart';

import '../hub_ui.dart';
import 'hub_google.dart';

/// Bottom sheet to enter Google OAuth details + AdMob publisher + Play bucket, and sign in.
/// Returns true when something changed (caller should reload).
Future<bool?> showGoogleSetup(BuildContext context, {bool needBucket = false}) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _Sheet(needBucket: needBucket),
    );

class _Sheet extends StatefulWidget {
  final bool needBucket;
  const _Sheet({required this.needBucket});
  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final _id = TextEditingController(), _secret = TextEditingController();
  final _pub = TextEditingController(), _bucket = TextEditingController();
  bool _busy = false, _signedIn = false;
  String? _msg;

  @override
  void initState() {
    super.initState();
    () async {
      final g = HubGoogle.instance;
      final o = await g.oauth();
      final c = await g.config();
      final s = await g.signedIn();
      if (!mounted) return;
      setState(() {
        _id.text = o['clientId'] ?? '';
        _secret.text = o['clientSecret'] ?? '';
        _pub.text = c.publisherId;
        _bucket.text = c.playBucket;
        _signedIn = s;
      });
    }();
  }

  Future<void> _save({bool signIn = false}) async {
    setState(() {
      _busy = true;
      _msg = null;
    });
    final g = HubGoogle.instance;
    await g.saveConfig(
      clientId: _id.text,
      clientSecret: _secret.text,
      publisherId: _pub.text,
      playBucket: _bucket.text,
    );
    var ok = _signedIn;
    if (signIn) {
      ok = await g.signIn();
      _msg = ok ? 'Signed in.' : 'Sign-in failed. ${g.lastError ?? ''}';
    } else {
      _msg = 'Saved.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _signedIn = ok;
    });
    if (signIn ? ok : true) Navigator.of(context).pop(true);
  }

  Widget _field(TextEditingController c, String label, String help, {bool secret = false, String? hint}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textOf(context))),
          const SizedBox(height: 2),
          Caption(help),
          const SizedBox(height: 8),
          TextField(
            controller: c,
            obscureText: secret,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(hintText: hint, contentPadding: const EdgeInsets.all(14)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Text('Google access', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.textOf(context))),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TagPill(_signedIn ? 'Signed in' : 'Not signed in', _signedIn ? AppColors.up : AppColors.warn),
            ),
            const SizedBox(height: 18),
            _field(_id, 'OAuth client ID', 'Google Cloud → Credentials → Desktop app client', hint: '1234-abc.apps.googleusercontent.com'),
            _field(_secret, 'OAuth client secret', 'Shown next to the client ID', secret: true),
            _field(_pub, 'AdMob publisher ID', 'AdMob → Settings → Account information', hint: 'pub-0000000000000000'),
            _field(_bucket, 'Play Console report bucket', 'Play Console → Download reports → Financial → Copy URI', hint: 'pubsite_prod_0000000000000000000'),
            if (_msg != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Caption(_msg!)),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _save(), child: const Text('Save'))),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _save(signIn: true),
                  child: Text(_signedIn ? 'Re-sign in' : 'Sign in with Google'),
                ),
              ),
            ]),
            if (_signedIn)
              TextButton(
                onPressed: _busy
                    ? null
                    : () async {
                        await HubGoogle.instance.signOut();
                        if (mounted) Navigator.of(context).pop(true);
                      },
                child: const Text('Sign out'),
              ),
          ]),
        ),
      );
}
