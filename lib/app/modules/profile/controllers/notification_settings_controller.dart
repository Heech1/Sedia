import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../services/notification_service.dart';
import '../../../services/preferences_service.dart';
import '../../../services/stock_alert_service.dart';
import '../../../widgets/app_feedback.dart';

/// Pengaturan peringatan stok menipis dan pengingat harian.
class NotificationSettingsController extends GetxController {
  NotificationSettingsController(this._prefs, this._stockAlert, this._notifications);

  final PreferencesService _prefs;
  final StockAlertService _stockAlert;
  final NotificationService _notifications;

  late final RxBool lowStockAlert = _prefs.lowStockAlertEnabled.obs;
  late final RxBool dailyReminder = _prefs.dailyReminderEnabled.obs;
  late final Rx<TimeOfDay> reminderTime = _prefs.dailyReminderTime.obs;

  Future<void> setLowStockAlert(bool value) async {
    if (value && !await _ensurePermission()) return;
    lowStockAlert.value = value;
    await _prefs.setLowStockAlertEnabled(value);
    if (value) await _stockAlert.evaluate();
  }

  Future<void> setDailyReminder(bool value) async {
    if (value && !await _ensurePermission()) return;
    dailyReminder.value = value;
    await _prefs.setDailyReminderEnabled(value);
    await _stockAlert.rescheduleDailyReminder();
  }

  Future<void> pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: reminderTime.value,
      helpText: 'Jam pengingat harian',
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked == null) return;
    reminderTime.value = picked;
    await _prefs.setDailyReminderTime(picked);
    await _stockAlert.rescheduleDailyReminder();
    AppSnackbar.success('Pengingat diatur pukul ${formatTime(picked)}');
  }

  String formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  Future<bool> _ensurePermission() async {
    final granted = await _notifications.requestPermission();
    if (!granted) {
      AppSnackbar.error('Izin notifikasi ditolak. Aktifkan di Pengaturan HP.');
    }
    return granted;
  }
}
