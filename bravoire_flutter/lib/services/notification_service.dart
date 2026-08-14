import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_strings.dart';

// ─── 결과 타입 ────────────────────────────────────────────────
enum NotifPermResult { granted, denied, permanentlyDenied }

enum BatteryExemptStatus {
  exempted,      // 이미 예외 처리됨
  restricted,    // 제한 중 (요청 필요)
  notApplicable, // iOS 등 해당 없음
}

class NotifSettings {
  const NotifSettings({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  final bool enabled;
  final int hour;
  final int minute;

  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);
  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  NotifSettings copyWith({bool? enabled, int? hour, int? minute}) => NotifSettings(
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
      );

  static const _kEnabled = 'notif_enabled';
  static const _kHour = 'notif_hour';
  static const _kMinute = 'notif_minute';

  static Future<NotifSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return NotifSettings(
      enabled: prefs.getBool(_kEnabled) ?? false,
      hour: prefs.getInt(_kHour) ?? 20,
      minute: prefs.getInt(_kMinute) ?? 0,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabled, enabled);
    await prefs.setInt(_kHour, hour);
    await prefs.setInt(_kMinute, minute);
  }
}

// ─── NotificationService ──────────────────────────────────────
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  static const _notifId = 0;
  static const _channelId = 'bravoire_daily';
  static const _langKey = 'is_english';

  bool _initialized = false;

  // ── 초기화 (앱 시작 시 1회) ──────────────────────────────────
  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    // 기기의 UTC offset으로 가장 가까운 타임존 자동 선택
    _setLocalTimezone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    _initialized = true;

    // 앱 재시작/재부팅 후 설정 복원
    await _restoreIfNeeded();
  }

  // ── 알림 권한 요청 ────────────────────────────────────────────
  Future<NotifPermResult> requestNotificationPermission() async {
    if (Platform.isIOS) {
      final plugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await plugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted == true
          ? NotifPermResult.granted
          : NotifPermResult.denied;
    }

    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      if (status.isGranted) return NotifPermResult.granted;
      if (status.isPermanentlyDenied) return NotifPermResult.permanentlyDenied;
      return NotifPermResult.denied;
    }

    return NotifPermResult.granted;
  }

  // ── 현재 알림 권한 상태 확인 ──────────────────────────────────
  Future<bool> hasNotificationPermission() async {
    if (Platform.isIOS) {
      final plugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final pending = await plugin?.checkPermissions();
      return pending?.isEnabled == true;
    }
    if (Platform.isAndroid) {
      return Permission.notification.isGranted;
    }
    return true;
  }

  // ── 배터리 최적화 상태 확인 ──────────────────────────────────
  Future<BatteryExemptStatus> getBatteryExemptStatus() async {
    if (!Platform.isAndroid) return BatteryExemptStatus.notApplicable;
    final status = await Permission.ignoreBatteryOptimizations.status;
    return status.isGranted
        ? BatteryExemptStatus.exempted
        : BatteryExemptStatus.restricted;
  }

  // ── 배터리 최적화 예외 요청 ──────────────────────────────────
  Future<bool> requestBatteryExemption() async {
    if (!Platform.isAndroid) return true;
    final status = await Permission.ignoreBatteryOptimizations.request();
    return status.isGranted;
  }

  Future<bool> _isEnglish() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_langKey) ?? false;
  }

  // ── 매일 반복 알림 등록 ──────────────────────────────────────
  Future<void> scheduleDailyReminder(int hour, int minute) async {
    await _plugin.cancel(_notifId);

    final s = AppStrings(isEnglish: await _isEnglish());

    await _plugin.zonedSchedule(
      _notifId,
      s.notifTitle,
      s.notifBody,
      _nextInstanceOf(hour, minute),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          s.notifChannelName,
          channelDescription: s.notifChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          // 절전 모드에서도 진동
          enableVibration: true,
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      // exactAllowWhileIdle: 절전/Doze 모드에서도 정확한 시간에 발사
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // time만 매칭 → 매일 반복
      matchDateTimeComponents: DateTimeComponents.time,
      // iOS 14 미만 호환 (현재 Flutter 최소 지원 iOS 버전 이상이므로 absoluteTime)
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ── 알림 취소 ────────────────────────────────────────────────
  Future<void> cancelReminder() async {
    await _plugin.cancel(_notifId);
  }

  // ── 재시작/재부팅 복원 ────────────────────────────────────────
  Future<void> _restoreIfNeeded() async {
    final settings = await NotifSettings.load();
    if (settings.enabled) {
      await scheduleDailyReminder(settings.hour, settings.minute);
    }
  }

  // ── 다음 알림 시각 계산 ──────────────────────────────────────
  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  // ── 기기 타임존 자동 설정 ────────────────────────────────────
  void _setLocalTimezone() {
    try {
      final abbrev = DateTime.now().timeZoneName;
      final offsetMin = DateTime.now().timeZoneOffset.inMinutes;

      // 약어 + offset 조합으로 빠르게 매핑 (DST 구분 포함)
      final ianaName = _quickTzLookup(abbrev, offsetMin);
      if (ianaName != null) {
        tz.setLocalLocation(tz.getLocation(ianaName));
        return;
      }

      // Fallback: 전체 DB 스캔
      final offsetSec = offsetMin * 60;
      tz.Location? best;
      int bestDiff = 999999;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        final diff =
            (tz.TZDateTime.now(loc).timeZoneOffset.inSeconds - offsetSec).abs();
        if (diff < bestDiff) {
          bestDiff = diff;
          best = loc;
          if (diff == 0) break;
        }
      }
      tz.setLocalLocation(best ?? tz.getLocation('Asia/Seoul'));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Seoul'));
    }
  }

  String? _quickTzLookup(String abbrev, int offsetMin) {
    return switch ('$abbrev:$offsetMin') {
      'KST:540'  => 'Asia/Seoul',
      'JST:540'  => 'Asia/Tokyo',
      'CST:480'  => 'Asia/Shanghai',
      'HKT:480'  => 'Asia/Hong_Kong',
      'SGT:480'  => 'Asia/Singapore',
      'IST:330'  => 'Asia/Kolkata',
      'NPT:345'  => 'Asia/Kathmandu',
      'GMT:0'    => 'Europe/London',
      'BST:60'   => 'Europe/London',
      'CET:60'   => 'Europe/Paris',
      'CEST:120' => 'Europe/Paris',
      'EET:120'  => 'Europe/Athens',
      'EEST:180' => 'Europe/Athens',
      'EST:-300' => 'America/New_York',
      'EDT:-240' => 'America/New_York',
      'CST:-360' => 'America/Chicago',
      'CDT:-300' => 'America/Chicago',
      'MST:-420' => 'America/Denver',
      'MDT:-360' => 'America/Denver',
      'PST:-480' => 'America/Los_Angeles',
      'PDT:-420' => 'America/Los_Angeles',
      'AEST:600' => 'Australia/Sydney',
      'AEDT:660' => 'Australia/Sydney',
      _ => null,
    };
  }
}
