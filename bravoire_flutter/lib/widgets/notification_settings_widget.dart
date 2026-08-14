import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/language_provider.dart';
import '../providers/notification_provider.dart';
import '../services/notification_service.dart';
import '../theme.dart';

class NotificationSettingsWidget extends ConsumerStatefulWidget {
  const NotificationSettingsWidget({super.key, this.compact = false});
  final bool compact;

  @override
  ConsumerState<NotificationSettingsWidget> createState() =>
      _NotificationSettingsWidgetState();
}

class _NotificationSettingsWidgetState
    extends ConsumerState<NotificationSettingsWidget> {
  bool _loading = false;
  BatteryExemptStatus _batteryStatus = BatteryExemptStatus.notApplicable;

  @override
  void initState() {
    super.initState();
    _checkBatteryStatus();
  }

  Future<void> _checkBatteryStatus() async {
    final status = await NotificationService.instance.getBatteryExemptStatus();
    if (mounted) setState(() => _batteryStatus = status);
  }

  Future<void> _handleToggleOn() async {
    setState(() => _loading = true);
    try {
      final s = ref.read(stringsProvider);
      final permResult =
          await NotificationService.instance.requestNotificationPermission();

      if (!mounted) return;

      if (permResult == NotifPermResult.permanentlyDenied) {
        _showPermDeniedDialog(s);
        return;
      }
      if (permResult == NotifPermResult.denied) {
        _showSnack('⚠️ ${s.notifPermNeeded}');
        return;
      }

      if (Platform.isAndroid &&
          _batteryStatus == BatteryExemptStatus.restricted) {
        await _showBatteryDialog(s);
        if (!mounted) return;
      }

      final current = ref.read(notificationProvider).valueOrNull;
      final picked = await showTimePicker(
        context: context,
        initialTime:
            current?.timeOfDay ?? const TimeOfDay(hour: 20, minute: 0),
        helpText: s.selectTimeTitle,
        builder: (ctx, child) => MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );

      if (!mounted || picked == null) return;

      await ref.read(notificationProvider.notifier).apply(NotifSettings(
            enabled: true,
            hour: picked.hour,
            minute: picked.minute,
          ));

      final timeStr =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      _showSnack(s.notifEnabledMsg(timeStr));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleToggleOff() async {
    setState(() => _loading = true);
    try {
      await ref.read(notificationProvider.notifier).setEnabled(false);
      _showSnack(ref.read(stringsProvider).notifDisabledMsg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleChangeTime() async {
    final s = ref.read(stringsProvider);
    final current = ref.read(notificationProvider).valueOrNull;
    final picked = await showTimePicker(
      context: context,
      initialTime:
          current?.timeOfDay ?? const TimeOfDay(hour: 20, minute: 0),
      helpText: s.changeTimeTitle,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;

    await ref.read(notificationProvider.notifier).setTime(picked.hour, picked.minute);
    final timeStr =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    _showSnack(s.timeChangedMsg(timeStr));
  }

  Future<void> _showBatteryDialog(s) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(s.batteryOptTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.batteryRestrictedDesc),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.bgFrom,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.battery_saver_outlined,
                      color: AppColors.accent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(s.batteryOptDesc,
                        style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.later),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await NotificationService.instance.requestBatteryExemption();
              if (mounted) await _checkBatteryStatus();
            },
            child: Text(s.allowButton),
          ),
        ],
      ),
    );
  }

  void _showPermDeniedDialog(s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.notifPermNeeded),
        content: Text(s.notifPermMsg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text(s.openSettings),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncSettings = ref.watch(notificationProvider);
    final s = ref.watch(stringsProvider);

    return asyncSettings.when(
      loading: () => const SizedBox(
          height: 48, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
      error: (e, _) => Text('Error: $e'),
      data: (settings) =>
          widget.compact ? _compactLayout(settings, s) : _fullLayout(settings, s),
    );
  }

  Widget _compactLayout(NotifSettings settings, s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.notifications_outlined,
                size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(s.dailyReminderTitle,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary)),
            ),
            if (_loading)
              const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
            else
              Switch(
                value: settings.enabled,
                onChanged: (v) =>
                    v ? _handleToggleOn() : _handleToggleOff(),
                activeThumbColor: AppColors.accent,
              ),
          ],
        ),
        if (settings.enabled)
          Padding(
            padding: const EdgeInsets.only(left: 28, bottom: 4),
            child: Row(
              children: [
                Text(
                  '${s.notifOnDesc(settings.timeLabel)}',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _handleChangeTime,
                  child: Text(
                    s.changeTime,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.accent,
                        decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        if (Platform.isAndroid &&
            settings.enabled &&
            _batteryStatus == BatteryExemptStatus.restricted)
          _BatteryWarningChip(
            label: s.batteryWarningChip,
            onTap: () async {
              await _showBatteryDialog(s);
            },
          ),
      ],
    );
  }

  Widget _fullLayout(NotifSettings settings, s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.notifSettingsTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: settings.enabled
                        ? AppColors.accent.withValues(alpha: 0.12)
                        : AppColors.muted,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    settings.enabled
                        ? Icons.notifications_active
                        : Icons.notifications_off_outlined,
                    color: settings.enabled
                        ? AppColors.accent
                        : AppColors.textSecondary,
                    size: 22,
                  ),
                ),
                title: Text(s.dailyReminderTitle),
                subtitle: Text(
                  settings.enabled
                      ? s.notifOnDesc(settings.timeLabel)
                      : s.notifOffDesc,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Switch(
                        value: settings.enabled,
                        onChanged: (v) =>
                            v ? _handleToggleOn() : _handleToggleOff(),
                        activeThumbColor: AppColors.accent,
                      ),
              ),
              if (settings.enabled) ...[
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.schedule,
                      color: AppColors.textSecondary, size: 22),
                  title: Text(s.notifTimeLabel),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        settings.timeLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right,
                          color: AppColors.textSecondary),
                    ],
                  ),
                  onTap: _handleChangeTime,
                ),
              ],
            ],
          ),
        ),
        if (Platform.isAndroid && settings.enabled) ...[
          const SizedBox(height: 16),
          _BatteryOptimizationCard(
            status: _batteryStatus,
            exemptedLabel: s.batteryExemptedLabel,
            restrictedLabel: s.batteryRestrictedLabel,
            exemptedDesc: s.batteryExemptedDesc,
            restrictedDesc: s.batteryRestrictedDesc,
            allowLabel: s.allow,
            onRequest: () async => _showBatteryDialog(s),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.muted,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.privacyNote,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BatteryWarningChip extends StatelessWidget {
  const _BatteryWarningChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 28, bottom: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.battery_alert, size: 12, color: Colors.orange),
              const SizedBox(width: 4),
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.orange)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BatteryOptimizationCard extends StatelessWidget {
  const _BatteryOptimizationCard({
    required this.status,
    required this.exemptedLabel,
    required this.restrictedLabel,
    required this.exemptedDesc,
    required this.restrictedDesc,
    required this.allowLabel,
    required this.onRequest,
  });

  final BatteryExemptStatus status;
  final String exemptedLabel;
  final String restrictedLabel;
  final String exemptedDesc;
  final String restrictedDesc;
  final String allowLabel;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final isExempted = status == BatteryExemptStatus.exempted;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isExempted
            ? Colors.green.withValues(alpha: 0.07)
            : Colors.orange.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExempted
              ? Colors.green.withValues(alpha: 0.3)
              : Colors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isExempted ? Icons.battery_charging_full : Icons.battery_alert,
            color: isExempted ? Colors.green : Colors.orange,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isExempted ? exemptedLabel : restrictedLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: isExempted ? Colors.green[700] : Colors.orange[800],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isExempted ? exemptedDesc : restrictedDesc,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (!isExempted) ...[
            const SizedBox(width: 8),
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onRequest,
              child: Text(allowLabel,
                  style: const TextStyle(color: Colors.orange, fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }
}
