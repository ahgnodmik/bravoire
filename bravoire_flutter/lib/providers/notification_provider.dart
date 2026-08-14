import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/notification_service.dart';

class NotificationNotifier extends AsyncNotifier<NotifSettings> {
  @override
  Future<NotifSettings> build() => NotifSettings.load();

  /// 설정 저장 + 스케줄 적용
  Future<void> apply(NotifSettings settings) async {
    state = AsyncData(settings);
    await settings.save();

    if (settings.enabled) {
      await NotificationService.instance
          .scheduleDailyReminder(settings.hour, settings.minute);
    } else {
      await NotificationService.instance.cancelReminder();
    }
  }

  Future<void> setEnabled(bool enabled) async {
    final current = state.valueOrNull ?? const NotifSettings(enabled: false, hour: 20, minute: 0);
    await apply(current.copyWith(enabled: enabled));
  }

  Future<void> setTime(int hour, int minute) async {
    final current = state.valueOrNull ?? const NotifSettings(enabled: false, hour: 20, minute: 0);
    await apply(current.copyWith(hour: hour, minute: minute));
  }
}

final notificationProvider =
    AsyncNotifierProvider<NotificationNotifier, NotifSettings>(
  NotificationNotifier.new,
);
