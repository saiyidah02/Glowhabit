import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/vanity_product.dart';

class VanityReminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void> _queue = Future.value();
  Future<bool>? _ready;
  static const _prefix = 'glowhabit-vanity:';

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> _initialize() async {
    if (!_supported) return false;
    tz_data.initializeTimeZones();
    return await _plugin.initialize(
          const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          ),
        ) ??
        false;
  }

  Future<bool> requestPermission() async {
    if (!await (_ready ??= _initialize())) return false;
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  void sync(String? uid, List<VanityProduct> products) {
    _queue = _queue.then((_) => _sync(uid, products)).catchError((
      Object error,
      StackTrace stack,
    ) {
      debugPrint('GlowHabit could not schedule expiry reminders: $error');
    });
  }

  Future<void> _sync(String? uid, List<VanityProduct> products) async {
    if (!await (_ready ??= _initialize())) return;
    final now = DateTime.now();
    final reminders = <String, ({DateTime when, String body})>{};
    for (final product in products) {
      final end = product.expiry;
      for (final offset in [VanityProduct.warningDays, 0]) {
        final when = DateTime(end.year, end.month, end.day - offset, 9);
        if (!when.isAfter(now)) continue;
        final key =
            '$_prefix$uid/${product.id}/${when.toUtc().toIso8601String()}';
        reminders[key] = (
          when: when,
          body: offset == 0
              ? '${product.name} expires today.'
              : '${product.name} expires in $offset days.',
        );
      }
    }

    final pending = await _plugin.pendingNotificationRequests();
    final usedIds = {for (final item in pending) item.id};
    for (final item in pending) {
      final key = item.payload;
      if (key == null || !key.startsWith(_prefix)) continue;
      if (reminders.remove(key) == null) {
        await _plugin.cancel(item.id);
        usedIds.remove(item.id);
      }
    }
    final ordered = reminders.entries.toList()
      ..sort((a, b) => a.value.when.compareTo(b.value.when));
    for (final entry in ordered) {
      var id = 0;
      for (final unit in entry.key.codeUnits) {
        id = (id * 31 + unit) & 0x7fffffff;
      }
      while (!usedIds.add(id)) {
        id = (id + 1) & 0x7fffffff;
      }
      await _plugin.zonedSchedule(
        id,
        'GlowHabit expiry reminder',
        entry.value.body,
        tz.TZDateTime.from(entry.value.when, tz.UTC),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'vanity_expiry',
            'Vanity expiry reminders',
            channelDescription: 'Reminders for products in your Vanity Shelf',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: entry.key,
      );
    }
  }
}
