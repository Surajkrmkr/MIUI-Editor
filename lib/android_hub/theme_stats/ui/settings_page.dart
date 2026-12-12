import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../core/app_theme.dart';
import '../data/drive_backup.dart';
import '../data/home_widget_sync.dart';
import '../data/stats_db.dart';
import '../state/providers.dart';
import 'login_screen.dart';
import 'notices_sheet.dart';
import 'widgets.dart';

final _driveStatusProvider = FutureProvider<(String?, DateTime?, String?)>((ref) async {
  ref.watch(dataVersionProvider);
  final d = ref.watch(driveProvider);
  final email = await d.connectedEmail();
  final last = await d.lastBackup();
  final clientId = await d.getClientId();
  return (email, last, clientId);
});

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  void _toast(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _relogin(BuildContext context, WidgetRef ref, Profile p) async {
    final id = await Navigator.of(context)
        .push(MaterialPageRoute<String>(builder: (_) => LoginScreen(profile: p)));
    if (id != null) await ref.read(syncProvider.notifier).run(force: true);
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Profile p) async {
    final c = TextEditingController(text: p.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Account name'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    await ref.read(dbProvider).renameProfile(p.id, name);
    ref.read(dataVersionProvider.notifier).bump();
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Profile p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${p.name}?'),
        content: const Text(
          'This signs the account out of this phone and deletes its saved history here. '
          'Your Drive backup is not changed.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.down),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(sessionsProvider).delete(p.id);
    await ref.read(dbProvider).deleteProfile(p.id);
    if (ref.read(selectedProfileProvider) == p.id) {
      ref.read(selectedProfileProvider.notifier).select(null);
    }
    ref.read(dataVersionProvider.notifier).bump();
  }

  Future<void> _drive(BuildContext context, WidgetRef ref, Future<String> Function(DriveBackup d) action) async {
    try {
      final msg = await action(ref.read(driveProvider));
      ref.read(dataVersionProvider.notifier).bump();
      if (context.mounted) _toast(context, msg);
    } catch (e) {
      final errStr = e.toString();
      if (context.mounted) {
        if (errStr.contains('28444') || errStr.contains('Developer console')) {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Google Sign-In Setup'),
              content: const SingleChildScrollView(
                child: Text(
                  'Google returned error 28444 (Developer console is not set up correctly).\n\n'
                  'Check these 3 items:\n'
                  '1. Client ID format: Must NOT start with "http://" or "https://". It should look like:\n'
                  '   123456789-xxx.apps.googleusercontent.com\n\n'
                  '2. Android Client ID: In the same Google Cloud project, make sure you created an Android OAuth Client with:\n'
                  '   • Package name: com.risecraft.theme_stats\n'
                  '   • SHA-1 fingerprint:\n'
                  '     F8:22:F2:27:C7:ED:A9:1F:0A:81:5F:D7:B3:73:60:05:CF:0E:21:C5\n\n'
                  '3. Test Users: In OAuth Consent Screen, ensure your Gmail is added under "Test users".',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ),
              actions: [
                FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Understood')),
              ],
            ),
          );
        } else {
          _toast(context, 'Google Drive: $e');
        }
      }
    }
  }

  Future<void> _editClientId(BuildContext context, WidgetRef ref, String? currentId) async {
    final c = TextEditingController(text: currentId ?? '');
    final newId = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Google Cloud Client ID'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your Web application OAuth Client ID from Google Cloud Console.\n\n'
              'Important: Do NOT include "http://" or "https://". It should look like:\n'
              '123456789-xxx.apps.googleusercontent.com',
              style: TextStyle(fontSize: 13, height: 1.35),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              autofocus: true,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'e.g. 123456789-xxx.apps.googleusercontent.com',
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newId != null) {
      await ref.read(driveProvider).setClientId(newId.isEmpty ? null : newId);
      ref.read(dataVersionProvider.notifier).bump();
      if (context.mounted) {
        _toast(context, newId.isEmpty ? 'Client ID cleared' : 'Client ID saved');
      }
    }
  }

  Future<void> _pinWidget(BuildContext context, WidgetRef ref, String providerName) async {
    await HomeWidgetSync.update(
      ref.read(dbProvider),
      sessions: ref.read(sessionsProvider),
      disabledIds: ref.read(disabledProfilesProvider),
    );
    if (await HomeWidget.isRequestPinWidgetSupported() ?? false) {
      await HomeWidget.requestPinWidget(androidName: providerName);
    } else if (context.mounted) {
      _toast(context, 'Long-press your home screen → Widgets → Theme Stats');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final disabledProfiles = ref.watch(disabledProfilesProvider);
    final sync = ref.watch(syncProvider);
    final drive = ref.watch(_driveStatusProvider).value;
    final email = drive?.$1;
    final last = drive?.$2;
    final clientId = drive?.$3;
    final currentThemeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 34, 4, 6),
            child: Text(
              'Settings',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.textOf(context),
              ),
            ),
          ),
        ),

        // Appearance Section
        const SectionTitle('Appearance'),
        Panel(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 20,
                    color: AppColors.textOf(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Theme mode',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.textOf(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.pillBgOf(context),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    for (final (mode, label, icon) in [
                      (ThemeMode.system, 'System', Icons.brightness_auto_rounded),
                      (ThemeMode.light, 'Light', Icons.light_mode_rounded),
                      (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
                    ])
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => ref.read(themeModeProvider.notifier).setMode(mode),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: currentThemeMode == mode
                                  ? AppColors.pillActiveOf(context)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icon,
                                  size: 15,
                                  color: currentThemeMode == mode
                                      ? AppColors.textOf(context)
                                      : AppColors.mutedOf(context),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: currentThemeMode == mode
                                        ? AppColors.textOf(context)
                                        : AppColors.mutedOf(context),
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
            ],
          ),
        ),

        SectionTitle(
          'Designer accounts & visibility',
          trailing: TextButton.icon(
            onPressed: () async {
              final id = await Navigator.of(context)
                  .push(MaterialPageRoute<String>(builder: (_) => const LoginScreen()));
              if (id != null) await ref.read(syncProvider.notifier).run(force: true);
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add'),
          ),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final p in profiles) ...[
                () {
                  final isEnabled = !disabledProfiles.contains(p.id);
                  return ListTile(
                    leading: Opacity(
                      opacity: isEnabled ? 1.0 : 0.45,
                      child: Avatar(p.name, url: p.avatar, size: 38),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isEnabled ? AppColors.textOf(context) : AppColors.mutedOf(context),
                            ),
                          ),
                        ),
                        if (!isEnabled)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: AppColors.cardHiOf(context),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'HIDDEN',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppColors.mutedOf(context),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(
                      p.needsLogin
                          ? 'Signed out — tap to sign in'
                          : '${isEnabled ? 'Visible on dashboard' : 'Hidden from stats'} · Synced ${Fmt.ago(p.lastSync)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: p.needsLogin || p.lastError != null ? AppColors.down : AppColors.mutedOf(context),
                      ),
                    ),
                    onTap: p.needsLogin ? () => _relogin(context, ref, p) : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch.adaptive(
                          value: isEnabled,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.accentOf(context),
                          onChanged: (val) {
                            ref.read(disabledProfilesProvider.notifier).setEnabled(p.id, val);
                          },
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert_rounded, color: AppColors.mutedOf(context), size: 20),
                          onSelected: (v) => switch (v) {
                            'toggle' => ref.read(disabledProfilesProvider.notifier).setEnabled(p.id, !isEnabled),
                            'rename' => _rename(context, ref, p),
                            'login' => _relogin(context, ref, p),
                            _ => _remove(context, ref, p),
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(isEnabled ? 'Hide from dashboard' : 'Show on dashboard'),
                            ),
                            const PopupMenuItem(value: 'rename', child: Text('Rename')),
                            const PopupMenuItem(value: 'login', child: Text('Sign in again')),
                            const PopupMenuItem(value: 'remove', child: Text('Remove')),
                          ],
                        ),
                      ],
                    ),
                  );
                }(),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Text(
                  'Toggle accounts on or off to choose which data appears in your dashboard totals, charts, weekly rankings, earnings, and home widgets.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.mutedOf(context), height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('Notifications & Alerts'),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: Icon(Icons.notifications_none_rounded, color: AppColors.textOf(context)),
            title: Text('Notification center', style: TextStyle(color: AppColors.textOf(context))),
            subtitle: Text('Review results, audit alerts, and Xiaomi announcements',
                style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12)),
            trailing: Icon(Icons.chevron_right_rounded, color: AppColors.mutedOf(context)),
            onTap: () => NoticesSheet.show(context),
          ),
        ),
        const SectionTitle('Sync'),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.sync_rounded, color: AppColors.textOf(context)),
                title: Text('Sync now', style: TextStyle(color: AppColors.textOf(context))),
                subtitle: Text(sync.running ? 'Syncing…' : (sync.message ?? 'Fetches the latest day from Xiaomi'),
                    style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12)),
                trailing: sync.running
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.accentOf(context),
                        ),
                      )
                    : null,
                onTap: sync.running ? null : () => ref.read(syncProvider.notifier).run(force: true, interactive: true),
              ),
              ListTile(
                leading: Icon(Icons.schedule_rounded, color: AppColors.textOf(context)),
                title: Text('Automatic sync', style: TextStyle(color: AppColors.textOf(context))),
                subtitle: Text(
                  'Runs in the background twice a day. Xiaomi publishes each day\'s numbers once (GMT+8).',
                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('Google Drive backup'),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  email == null ? Icons.add_to_drive_rounded : Icons.cloud_done_rounded,
                  color: email == null ? AppColors.orange : AppColors.up,
                ),
                title: Text(
                  email ?? 'Connect Google Drive',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOf(context),
                  ),
                ),
                subtitle: Text(
                  email == null
                      ? 'Keeps your full history safe in your own Drive'
                      : 'Last backup ${last == null ? 'never' : Fmt.ago(last.millisecondsSinceEpoch)} · syncs automatically',
                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12),
                ),
                onTap: email == null
                    ? () => _drive(context, ref, (d) async => 'Connected ${await d.connect()}')
                    : null,
              ),
              if (email != null) ...[
                SwitchListTile(
                  secondary: const Icon(Icons.cloud_sync_rounded, color: AppColors.up),
                  title: Text(
                    'Daily auto-backup',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textOf(context)),
                  ),
                  subtitle: Text(
                    'Automatically pushes a snapshot to Drive whenever daily stats refresh from Xiaomi',
                    style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12),
                  ),
                  value: ref.watch(autoBackupProvider).value ?? true,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.accentOf(context),
                  onChanged: (val) async {
                    await ref.read(driveProvider).setAutoBackupEnabled(val);
                    ref.read(dataVersionProvider.notifier).bump();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.backup_rounded, color: AppColors.orange),
                  title: Text('Back up now', style: TextStyle(color: AppColors.textOf(context))),
                  subtitle: Text('Creates a compressed encrypted snapshot in Drive immediately',
                      style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12)),
                  onTap: () => _drive(context, ref,
                      (d) async => await d.backup() ? 'Backed up to Drive' : 'Backup cancelled'),
                ),
                ListTile(
                  leading: const Icon(Icons.settings_backup_restore_rounded, color: AppColors.orange),
                  title: Text('Restore from Drive', style: TextStyle(color: AppColors.textOf(context))),
                  subtitle: Text('Merges Drive backup into this phone\'s history',
                      style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12)),
                  onTap: () => _drive(context, ref, (d) async {
                    final n = await d.restore();
                    return n == null ? 'Restore cancelled' : (n == 0 ? 'No backup found' : 'Restored $n records');
                  }),
                ),
                ListTile(
                  leading: Icon(Icons.link_off_rounded, color: AppColors.mutedOf(context)),
                  title: Text('Disconnect Drive', style: TextStyle(color: AppColors.textOf(context))),
                  onTap: () => _drive(context, ref, (d) async {
                    await d.disconnect();
                    return 'Drive disconnected';
                  }),
                ),
              ],
              ListTile(
                leading: Icon(Icons.key_rounded, color: AppColors.mutedOf(context)),
                title: Text('OAuth Web Client ID', style: TextStyle(color: AppColors.textOf(context))),
                subtitle: Text(
                  clientId != null && clientId.isNotEmpty
                      ? '${clientId.substring(0, (clientId.length).clamp(0, 16))}...'
                      : 'Default / Not configured manually',
                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12),
                ),
                trailing: Icon(Icons.edit_outlined, size: 18, color: AppColors.mutedOf(context)),
                onTap: () => _editClientId(context, ref, clientId),
              ),
            ],
          ),
        ),
        SectionTitle(
          'Home-screen widgets',
          trailing: TextButton.icon(
            onPressed: () async {
              await HomeWidgetSync.update(
                ref.read(dbProvider),
                sessions: ref.read(sessionsProvider),
                disabledIds: ref.read(disabledProfilesProvider),
              );
              if (context.mounted) _toast(context, 'Widgets refreshed with latest stats');
            },
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Refresh'),
          ),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              // Widget 1: Quick Glance
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cardHiOf(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.lineOf(context),
                    ),
                  ),
                  child: const Icon(Icons.speed_rounded, color: AppColors.orange, size: 22),
                ),
                title: Row(
                  children: [
                    Text(
                      'Quick Glance',
                      style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textOf(context)),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: AppColors.cardHiOf(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '2×2',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  'Yesterday\'s downloads, trend % and 7-day total',
                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12),
                ),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentOf(context),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _pinWidget(context, ref, HomeWidgetSync.quickGlanceProvider),
                  child: const Text('Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
              Divider(height: 1, indent: 64, color: AppColors.lineOf(context)),

              // Widget 2: Complete Dashboard
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cardHiOf(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.lineOf(context),
                    ),
                  ),
                  child: Icon(Icons.dashboard_customize_rounded, color: AppColors.accentOf(context), size: 22),
                ),
                title: Row(
                  children: [
                    Text(
                      'Full Dashboard',
                      style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textOf(context)),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: AppColors.cardHiOf(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '4×2',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  'Downloads, 7D series, MTD revenue and weekly top designer',
                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12),
                ),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentOf(context),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _pinWidget(context, ref, HomeWidgetSync.dashboardProvider),
                  child: const Text('Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
              Divider(height: 1, indent: 64, color: AppColors.lineOf(context)),

              // Widget 3: Monetization & Revenue
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cardHiOf(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.lineOf(context),
                    ),
                  ),
                  child: const Icon(Icons.monetization_on_rounded, color: AppColors.up, size: 22),
                ),
                title: Row(
                  children: [
                    Text(
                      'Revenue & Balance',
                      style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textOf(context)),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: AppColors.cardHiOf(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '3×2',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mutedOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  'Month earnings, Flow vs Paid breakdown and pending settlement',
                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 12),
                ),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentOf(context),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _pinWidget(context, ref, HomeWidgetSync.earningsProvider),
                  child: const Text('Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'Tip: You can also long-press anywhere on your phone home screen, choose Widgets → Theme Stats, and place any widget.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.mutedOf(context), height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Data comes from Xiaomi Theme Design Station using your own sign-in. '
          'Sessions stay encrypted on this phone and are never uploaded.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.mutedOf(context), fontSize: 11.5),
        ),
      ],
    );
  }
}
