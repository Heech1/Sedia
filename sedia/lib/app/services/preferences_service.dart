import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/user_profile.dart';

/// Penyimpanan pengaturan kecil (key-value) dengan `shared_preferences`.
class PreferencesService extends GetxService {
  late final SharedPreferences _prefs;

  static const _onboardingSeen = 'onboarding_seen';
  static const _profile = 'cached_profile';
  static const _reminderEnabled = 'daily_reminder_enabled';
  static const _reminderMinutes = 'daily_reminder_minutes';
  static const _lowStockAlert = 'low_stock_alert_enabled';
  static String _lastPulled(String uid, String collection) => 'last_pulled_${uid}_$collection';
  static String _lastSynced(String uid) => 'last_synced_$uid';

  Future<PreferencesService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  bool get onboardingSeen => _prefs.getBool(_onboardingSeen) ?? false;
  Future<void> setOnboardingSeen() => _prefs.setBool(_onboardingSeen, true);

  /// Profil disimpan lokal agar nama toko tetap tampil saat offline.
  UserProfile? get cachedProfile {
    final raw = _prefs.getString(_profile);
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> cacheProfile(UserProfile profile) => _prefs.setString(_profile, jsonEncode(profile.toJson()));

  Future<void> clearProfile() => _prefs.remove(_profile);

  bool get lowStockAlertEnabled => _prefs.getBool(_lowStockAlert) ?? true;
  Future<void> setLowStockAlertEnabled(bool value) => _prefs.setBool(_lowStockAlert, value);

  bool get dailyReminderEnabled => _prefs.getBool(_reminderEnabled) ?? true;
  Future<void> setDailyReminderEnabled(bool value) => _prefs.setBool(_reminderEnabled, value);

  /// Jam pengingat harian, default 07.00.
  TimeOfDay get dailyReminderTime {
    final minutes = _prefs.getInt(_reminderMinutes) ?? 7 * 60;
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  Future<void> setDailyReminderTime(TimeOfDay time) =>
      _prefs.setInt(_reminderMinutes, time.hour * 60 + time.minute);

  int lastPulledAt(String uid, String collection) => _prefs.getInt(_lastPulled(uid, collection)) ?? 0;

  Future<void> setLastPulledAt(String uid, String collection, int millis) =>
      _prefs.setInt(_lastPulled(uid, collection), millis);

  DateTime? lastSyncedAt(String uid) {
    final millis = _prefs.getInt(_lastSynced(uid));
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setLastSyncedAt(String uid, DateTime time) =>
      _prefs.setInt(_lastSynced(uid), time.millisecondsSinceEpoch);
}
