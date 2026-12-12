import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'threads/api.dart' show readAdminKey;

const _pref = 'hub_purchase_alerts';
const _endpoint = 'https://asia-south1-wallrio-promo.cloudfunctions.net/registerDevice';
const _jobsChannel = AndroidNotificationChannel('jobs', 'Job matches', description: 'New jobs that match your profile', importance: Importance.high);
const _channel = AndroidNotificationChannel('purchases', 'Purchases', description: 'New purchases, renewals and refunds', importance: Importance.high);

/// Real-time purchase alerts: Google tells our backend about each purchase, the backend
/// pushes it to this phone through Firebase Cloud Messaging.
abstract final class PurchaseAlerts {
  static final _local = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<bool> enabled() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_pref) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _init() async {
    if (_ready) return;
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    await _local.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    await _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(_channel);
    await _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(_jobsChannel);
    // The system shows pushes by itself while the app is closed; show them here when it is open.
    FirebaseMessaging.onMessage.listen((m) {
      final n = m.notification;
      if (n == null) return;
      _local.show(
        m.hashCode,
        n.title,
        n.body,
        NotificationDetails(android: AndroidNotificationDetails(m.data['module'] == 'jobs' ? _jobsChannel.id : _channel.id, m.data['module'] == 'jobs' ? _jobsChannel.name : _channel.name, styleInformation: BigTextStyleInformation(n.body ?? ''), importance: Importance.high, priority: Priority.high)),
      );
    });
    FirebaseMessaging.instance.onTokenRefresh.listen((t) => _send(t, remove: false));
    _ready = true;
  }

  static Future<String?> _send(String token, {required bool remove, bool? jobs, bool? fonts}) async {
    final key = await readAdminKey();
    if (key == null || key.isEmpty) return 'Open Threads once and enter the admin key first.';
    try {
      final res = await http
          .post(Uri.parse(_endpoint), headers: {'x-admin-key': key, 'content-type': 'application/json'}, body: jsonEncode({'token': token, 'remove': remove, if (jobs != null) 'jobs': jobs, if (fonts != null) 'fonts': fonts}))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 403) return 'The admin key was rejected.';
      if (res.statusCode != 200) return 'Server returned ${res.statusCode}.';
      return null;
    } catch (e) {
      return 'No connection to the server.';
    }
  }

  /// Turns alerts on. Returns null on success, or a short reason it did not work.
  static Future<String?> enable() async {
    try {
      await _init();
      final perm = await FirebaseMessaging.instance.requestPermission();
      if (perm.authorizationStatus == AuthorizationStatus.denied) return 'Notifications are blocked for this app in system settings.';
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return 'Could not get a push token from Google.';
      final err = await _send(token, remove: false);
      if (err != null) return err;
      await (await SharedPreferences.getInstance()).setBool(_pref, true);
      return null;
    } catch (e) {
      return 'Could not turn on alerts: $e';
    }
  }

  static const _jobsPref = 'hub_jobs_alerts';

  static Future<bool> jobsEnabled() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_jobsPref) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Coach + Job Hunt notifications for THIS phone only. Returns null on success.
  static Future<String?> setJobs(bool on) async {
    try {
      await _init();
      if (on) {
        final perm = await FirebaseMessaging.instance.requestPermission();
        if (perm.authorizationStatus == AuthorizationStatus.denied) return 'Notifications are blocked for this app in system settings.';
      }
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return 'Could not get a push token from Google.';
      final err = await _send(token, remove: false, jobs: on);
      if (err != null) return err;
      await (await SharedPreferences.getInstance()).setBool(_jobsPref, on);
      return null;
    } catch (e) {
      return 'Could not change notifications: $e';
    }
  }

  static const _fontsPref = 'fonts_alerts_on';

  static Future<bool> fontsEnabled() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_fontsPref) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Fonts Hub batch notifications for THIS phone only. Returns null on success.
  static Future<String?> setFonts(bool on) async {
    try {
      await _init();
      if (on) {
        final perm = await FirebaseMessaging.instance.requestPermission();
        if (perm.authorizationStatus == AuthorizationStatus.denied) return 'Notifications are blocked for this app in system settings.';
      }
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return 'Could not get a push token from Google.';
      final err = await _send(token, remove: false, fonts: on);
      if (err != null) return err;
      await (await SharedPreferences.getInstance()).setBool(_fontsPref, on);
      return null;
    } catch (e) {
      return 'Could not change notifications: $e';
    }
  }

  static Future<void> disable() async {
    try {
      await _init();
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _send(token, remove: true);
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
    await (await SharedPreferences.getInstance()).setBool(_pref, false);
  }

  /// On app start: if alerts are on, make sure the token on the server is current.
  static Future<void> resume() async {
    if (!await enabled()) return;
    try {
      await _init();
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _send(token, remove: false);
    } catch (_) {}
  }
}
