import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../core/dates.dart';
import 'api/xiaomi_api.dart';
import 'session_store.dart';
import 'stats_db.dart';

/// Pushes combined numbers to all Android home-screen widgets:
/// 1. [quickGlanceProvider] (`StatsWidgetProvider`) - 2x2 Quick Glance
/// 2. [dashboardProvider] (`StatsDashboardWidgetProvider`) - 4x2 Complete Dashboard
/// 3. [earningsProvider] (`StatsEarningsWidgetProvider`) - 3x2 Monetization Overview
abstract final class HomeWidgetSync {
  static const quickGlanceProvider = 'StatsWidgetProvider';
  static const dashboardProvider = 'StatsDashboardWidgetProvider';
  static const earningsProvider = 'StatsEarningsWidgetProvider';

  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const _disabledKey = 'disabled_profile_ids';

  static Future<void> update(
    StatsDb db, {
    Set<String>? disabledIds,
    SessionStore? sessions,
  }) async {
    try {
      Set<String> effectiveDisabled = disabledIds ?? {};
      if (disabledIds == null) {
        final raw = await _storage.read(key: _disabledKey);
        if (raw != null && raw.isNotEmpty) {
          effectiveDisabled = raw.split(',').where((s) => s.isNotEmpty).toSet();
        }
      }

      final allProfiles = await db.profiles();
      final activeProfiles = allProfiles.where((p) => !effectiveDisabled.contains(p.id)).toList();
      final ids = [for (final p in activeProfiles) p.id];
      final fmt = NumberFormat.decimalPattern('en_IN');

      if (ids.isEmpty) {
        // All accounts disabled or none configured
        await _clearWidgets();
        return;
      }

      final last = await db.latestDate(ids);
      final accountsText = ids.length == 1 ? '1 account' : '${ids.length} accounts';

      // 1. Compute Downloads Metrics
      var dayStr = '—';
      var labelStr = 'Open Theme Stats';
      var changeStr = '';
      var isUp = true;
      var weekStr = '';
      var weekNum = 0;
      var dayVal = 0;

      if (last != null) {
        final s = await db.series(ids, Ymd.addDays(last, -14), last);
        dayVal = s[last] ?? 0;
        final prev = s[Ymd.addDays(last, -1)] ?? 0;
        weekNum = await db.total(ids, Ymd.addDays(last, -6), last);
        final change = prev == 0 ? null : (dayVal - prev) / prev * 100;

        dayStr = fmt.format(dayVal);
        labelStr = 'Downloads · ${Ymd.short(last)}';
        changeStr = change == null ? '' : '${change >= 0 ? '▲ +' : '▼ '}${change.abs().toStringAsFixed(1)}%';
        isUp = change == null || change >= 0;
        weekStr = '7D: ${fmt.format(weekNum)}';
      }

      // 2. Compute Weekly Top Designer
      var topDesignerName = '—';
      var topDesignerStat = '';
      if (last != null) {
        final weekFrom = Ymd.addDays(last, -6);
        final weekTo = last;
        Profile? bestP;
        var bestDownloads = -1;
        var totalWeekAll = 0;

        for (final p in activeProfiles) {
          final count = await db.total([p.id], weekFrom, weekTo);
          totalWeekAll += count;
          if (count > bestDownloads) {
            bestDownloads = count;
            bestP = p;
          }
        }

        if (bestP != null && bestDownloads > 0) {
          topDesignerName = bestP.name;
          final share = totalWeekAll > 0 ? (bestDownloads / totalWeekAll * 100).round() : 100;
          topDesignerStat = '${fmt.format(bestDownloads)} ($share%)';
        }
      }

      // 3. Compute or Fetch Revenue Metrics
      var totalRevenue = 0.0;
      var totalFlow = 0.0;
      var totalPaid = 0.0;
      var totalRemainder = 0.0;
      var hasRevenueData = false;

      if (sessions != null) {
        for (final p in activeProfiles) {
          try {
            final api = XiaomiApi(sessions.jar(p.id));
            final stats = await api.revenueStats('CURRENT_MONTH');
            final remainder = await api.revenueRemainder();
            totalRevenue += stats.total > 0 ? stats.total : (stats.paid + stats.flow);
            totalFlow += stats.flow;
            totalPaid += stats.paid;
            totalRemainder += remainder;
            hasRevenueData = true;
          } catch (_) {}
        }
      }

      // Retrieve cached revenue if live fetch wasn't performed or returned 0
      final cachedRev = await HomeWidget.getWidgetData<String>('dash_revenue', defaultValue: '—');
      final revStr = hasRevenueData
          ? '\$${totalRevenue.toStringAsFixed(2)}'
          : (cachedRev != null && cachedRev != '—' ? cachedRev : '—');

      final flowStr = hasRevenueData ? '\$${totalFlow.toStringAsFixed(2)}' : '—';
      final paidStr = hasRevenueData ? '\$${totalPaid.toStringAsFixed(2)}' : '—';
      final remainderStr = hasRevenueData
          ? 'Pending: \$${totalRemainder.toStringAsFixed(2)}'
          : 'Pending: —';

      // 4. Save Data for Widget 1: Quick Glance (2x2)
      await HomeWidget.saveWidgetData('day', dayStr);
      await HomeWidget.saveWidgetData('label', labelStr);
      await HomeWidget.saveWidgetData('change', changeStr);
      await HomeWidget.saveWidgetData('up', isUp);
      await HomeWidget.saveWidgetData('week', weekStr);
      await HomeWidget.saveWidgetData('accounts', accountsText);

      // 5. Save Data for Widget 2: Full Dashboard (4x2)
      await HomeWidget.saveWidgetData('dash_downloads', dayStr);
      await HomeWidget.saveWidgetData('dash_change', changeStr);
      await HomeWidget.saveWidgetData('dash_up', isUp);
      await HomeWidget.saveWidgetData('dash_week', weekStr);
      await HomeWidget.saveWidgetData('dash_accounts', accountsText);
      await HomeWidget.saveWidgetData('dash_revenue', revStr);
      await HomeWidget.saveWidgetData('dash_revenue_sub', 'Flow $flowStr · Paid $paidStr');
      await HomeWidget.saveWidgetData('dash_remainder', remainderStr);
      await HomeWidget.saveWidgetData('dash_designer', topDesignerName);
      await HomeWidget.saveWidgetData('dash_designer_stat', topDesignerStat);
      await HomeWidget.saveWidgetData('dash_designer_sub', 'Weekly leader');
      final nowTime = DateFormat('HH:mm').format(DateTime.now());
      await HomeWidget.saveWidgetData('dash_footer', 'Theme Stats · Synced at $nowTime');

      // 6. Save Data for Widget 3: Earnings & Balance (3x2)
      final monthName = DateFormat('MMMM yyyy').format(DateTime.now()).toUpperCase();
      await HomeWidget.saveWidgetData('earn_period', monthName);
      await HomeWidget.saveWidgetData('earn_total', revStr);
      await HomeWidget.saveWidgetData('earn_flow', flowStr);
      await HomeWidget.saveWidgetData('earn_paid', paidStr);
      await HomeWidget.saveWidgetData('earn_remainder', 'Balance settlement: \$$totalRemainder');
      await HomeWidget.saveWidgetData('earn_accounts', accountsText);

      // 7. Push updates to all registered receivers
      await HomeWidget.updateWidget(androidName: quickGlanceProvider);
      await HomeWidget.updateWidget(androidName: dashboardProvider);
      await HomeWidget.updateWidget(androidName: earningsProvider);
    } catch (e) {
      debugPrint('[HomeWidgetSync] update error: $e');
    }
  }

  static Future<void> _clearWidgets() async {
    await HomeWidget.saveWidgetData('day', '—');
    await HomeWidget.saveWidgetData('label', 'All accounts hidden or none active');
    await HomeWidget.saveWidgetData('change', '');
    await HomeWidget.saveWidgetData('up', true);
    await HomeWidget.saveWidgetData('week', '');
    await HomeWidget.saveWidgetData('accounts', '0 active');

    await HomeWidget.saveWidgetData('dash_downloads', '—');
    await HomeWidget.saveWidgetData('dash_change', '');
    await HomeWidget.saveWidgetData('dash_up', true);
    await HomeWidget.saveWidgetData('dash_week', '0 active accounts');
    await HomeWidget.saveWidgetData('dash_accounts', '0 active');
    await HomeWidget.saveWidgetData('dash_revenue', '—');
    await HomeWidget.saveWidgetData('dash_revenue_sub', 'No active accounts');
    await HomeWidget.saveWidgetData('dash_remainder', '');
    await HomeWidget.saveWidgetData('dash_designer', '—');
    await HomeWidget.saveWidgetData('dash_designer_stat', '');
    await HomeWidget.saveWidgetData('dash_footer', 'Open app to enable profiles');

    await HomeWidget.saveWidgetData('earn_total', '—');
    await HomeWidget.saveWidgetData('earn_flow', '—');
    await HomeWidget.saveWidgetData('earn_paid', '—');
    await HomeWidget.saveWidgetData('earn_remainder', 'No active profiles');
    await HomeWidget.saveWidgetData('earn_accounts', '0 active');

    await HomeWidget.updateWidget(androidName: quickGlanceProvider);
    await HomeWidget.updateWidget(androidName: dashboardProvider);
    await HomeWidget.updateWidget(androidName: earningsProvider);
  }
}
