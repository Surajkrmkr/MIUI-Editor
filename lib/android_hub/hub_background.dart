import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'admob/admob_module.dart' show admobGlance;
import 'hub_widgets.dart';
import 'revenue/play_data.dart';
import 'threads/threads_module.dart' show threadsGlance;

const _notifyPref = 'hub_daily_summary';
const _summaryTask = 'hub-daily-summary';
const _widgetTask = 'hub-widget-refresh';

final _notifications = FlutterLocalNotificationsPlugin();

class Summary {
  Summary({this.admob, this.admobCurrency = 'USD', this.play, this.admobYesterday, this.playYesterday, this.threads});
  final double? admob, admobYesterday, play, playYesterday;
  final String admobCurrency;
  final int? threads;
}

abstract final class HubBackground {
  static Future<bool> summaryEnabled() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_notifyPref) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Turns the 9:00 summary on or off. Asks for notification permission when turning on.
  static Future<bool> setSummary(bool on) async {
    final prefs = await SharedPreferences.getInstance();
    if (on) {
      await _init();
      final ok = await _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      if (ok == false) return false;
    }
    await prefs.setBool(_notifyPref, on);
    await schedule();
    return true;
  }

  /// Registers the background jobs: a 9:00 summary (if enabled) and a widget refresh every 3 hours.
  static Future<void> schedule() async {
    try {
      await Workmanager().registerPeriodicTask(
        _widgetTask,
        _widgetTask,
        frequency: const Duration(hours: 3),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
      if (await summaryEnabled()) {
        final now = DateTime.now();
        var at = DateTime(now.year, now.month, now.day, 9);
        if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
        await Workmanager().registerPeriodicTask(
          _summaryTask,
          _summaryTask,
          frequency: const Duration(hours: 24),
          initialDelay: at.difference(now),
          constraints: Constraints(networkType: NetworkType.connected),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
        );
      } else {
        await Workmanager().cancelByUniqueName(_summaryTask);
      }
    } catch (_) {}
  }

  static Future<void> _init() => _notifications.initialize(
        const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      );

  /// Fetches today's numbers. Anything that is not set up or offline stays null.
  static Future<Summary> fetch() async {
    final a = await admobGlance();
    double? p, py;
    try {
      final d = await loadPlayData(force: true);
      final t = PlayData.today();
      p = d.revenue(t, PlayData.dayOffset(1));
      py = d.revenue(PlayData.dayOffset(-1), t);
    } catch (_) {}
    final th = await threadsGlance();
    return Summary(
      admob: a?.today,
      admobYesterday: a?.yesterday,
      admobCurrency: a?.currency ?? 'USD',
      play: p,
      playYesterday: py,
      threads: th,
    );
  }

  static Future<void> updateWidget(Summary s) async {
    final usd = s.admobCurrency == 'USD';
    final double today = (usd ? s.admob ?? 0.0 : 0.0) + (s.play ?? 0.0);
    final double yesterday = (usd ? s.admobYesterday ?? 0.0 : 0.0) + (s.playYesterday ?? 0.0);
    final change = pctChange(today, yesterday);
    await HomeWidget.saveWidgetData('earned_value', money(today, 'USD'));
    await HomeWidget.saveWidgetData('earned_change', change == null ? '' : '${change >= 0 ? '▲' : '▼'} ${change.abs().toStringAsFixed(0)}% vs yesterday');
    await HomeWidget.saveWidgetData('earned_up', (change ?? 0) >= 0);
    await HomeWidget.saveWidgetData('earned_split', [
      if (s.admob != null) 'AdMob ${money(s.admob!, s.admobCurrency)}',
      if (s.play != null) 'Play ${money(s.play!, 'USD')}',
    ].join('  ·  '));
    await HomeWidget.updateWidget(androidName: 'EarnedWidgetProvider');
  }

  static Future<void> notifySummary(Summary s) async {
    await _init();
    final lines = <String>[
      if (s.admobYesterday != null) 'AdMob ${money(s.admobYesterday!, s.admobCurrency)}',
      if (s.playYesterday != null) 'Play ${money(s.playYesterday!, 'USD')}',
      if (s.threads != null) '${compactNum(s.threads!)} Threads views (7 days)',
    ];
    if (lines.isEmpty) return;
    final usd = s.admobCurrency == 'USD';
    final double total = (usd ? s.admobYesterday ?? 0.0 : 0.0) + (s.playYesterday ?? 0.0);
    await _notifications.show(
      7001,
      'Yesterday: ${money(total, 'USD')}',
      lines.join('  ·  '),
      const NotificationDetails(
        android: AndroidNotificationDetails('daily_summary', 'Daily summary', channelDescription: 'Yesterday\'s earnings, once a morning', importance: Importance.defaultImportance),
      ),
    );
  }
}

/// Runs one of this file's background jobs. Called from Theme Stats' dispatcher
/// because Android allows only one background entry point per app.
Future<void> runHubTask(String task) async {
  try {
    final s = await HubBackground.fetch();
    await HubBackground.updateWidget(s);
    if (task == _summaryTask && await HubBackground.summaryEnabled()) await HubBackground.notifySummary(s);
  } catch (_) {}
}

bool isHubTask(String task) => task == _summaryTask || task == _widgetTask;
