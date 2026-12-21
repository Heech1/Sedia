import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/utils/formatters.dart';
import '../data/models/enums.dart';
import '../data/models/product.dart';

/// Notifikasi lokal: peringatan stok menipis dan pengingat harian.
///
/// Ketukan notifikasi diteruskan lewat [onTap] berupa payload teks:
/// `product:<id>` atau `restock`.
class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const int _dailyReminderId = 1000;
  static const String payloadRestock = 'restock';
  static const String _productPrefix = 'product:';

  static const AndroidNotificationDetails _lowStockChannel = AndroidNotificationDetails(
    'low_stock',
    'Stok menipis',
    channelDescription: 'Peringatan saat stok barang mencapai batas minimum',
    importance: Importance.high,
    priority: Priority.high,
    color: Color(0xFF1A56E8),
  );

  /// Teks panjang (daftar nama barang) tetap terbaca utuh saat dibuka.
  static AndroidNotificationDetails _reminderChannel(String body) => AndroidNotificationDetails(
    'daily_reminder',
    'Pengingat harian',
    channelDescription: 'Pengingat kulakan dan pencatatan stok setiap hari',
    color: const Color(0xFF1A56E8),
    styleInformation: BigTextStyleInformation(body),
  );

  /// Payload yang membuka aplikasi dari notifikasi, diproses setelah login.
  String? _launchPayload;

  /// Diisi oleh lapisan navigasi untuk menangani ketukan notifikasi.
  void Function(String payload)? onTap;

  Future<NotificationService> init() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }

    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) onTap?.call(payload);
      },
    );

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchPayload = launch?.notificationResponse?.payload;
    }
    return this;
  }

  /// Ambil (sekali) payload notifikasi yang membuka aplikasi.
  String? consumeLaunchPayload() {
    final payload = _launchPayload;
    _launchPayload = null;
    return payload;
  }

  static String productPayload(String id) => '$_productPrefix$id';

  static String? productIdFromPayload(String payload) =>
      payload.startsWith(_productPrefix) ? payload.substring(_productPrefix.length) : null;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Minta izin notifikasi (Android 13+). Mengembalikan `true` bila diizinkan.
  Future<bool> requestPermission() async => await _android?.requestNotificationsPermission() ?? true;

  Future<void> showLowStock(Product product) async {
    final isEmpty = product.status == StockStatus.empty;
    final stock = '${Formatters.quantity(product.stock)} ${product.unit}';
    final min = '${Formatters.quantity(product.minStock)} ${product.unit}';
    await _plugin.show(
      id: product.id.hashCode & 0x7fffffff,
      title: isEmpty ? 'Stok habis: ${product.name}' : 'Stok menipis: ${product.name}',
      body: isEmpty
          ? 'Barang ini sudah habis. Masukkan ke daftar kulakan.'
          : 'Sisa $stock (minimum $min). Saatnya kulakan.',
      notificationDetails: const NotificationDetails(android: _lowStockChannel),
      payload: productPayload(product.id),
    );
  }

  /// Jadwalkan pengingat harian pada [time], berulang setiap hari.
  ///
  /// Isinya ditulis saat dijadwalkan, dan dijadwalkan ulang setiap kali stok
  /// berubah. Karena stok hanya berubah lewat aplikasi, isi pengingat selalu
  /// sesuai data terakhir walau aplikasi tidak dibuka berhari-hari.
  Future<void> scheduleDailyReminder({required TimeOfDay time, required List<Product> needRestock}) async {
    await _plugin.cancel(id: _dailyReminderId);
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (!scheduled.isAfter(now)) scheduled = scheduled.add(const Duration(days: 1));

    final content = reminderContent(needRestock);
    // Alarm tepat waktu bila diizinkan; kalau tidak, Android boleh menundanya.
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      scheduledDate: scheduled,
      title: content.title,
      body: content.body,
      notificationDetails: NotificationDetails(android: _reminderChannel(content.body)),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: needRestock.isEmpty ? null : payloadRestock,
    );
  }

  /// Judul dan isi pengingat harian. Bila semua aman, pengingat tetap
  /// muncul sebagai ajakan mencatat barang masuk/keluar hari ini.
  static ({String title, String body}) reminderContent(List<Product> needRestock) {
    if (needRestock.isEmpty) {
      return (
        title: 'Semua stok aman',
        body: 'Jangan lupa catat barang masuk dan keluar hari ini supaya stok tetap akurat.',
      );
    }
    const shown = 3;
    final names = needRestock.take(shown).map((p) => p.name).toList();
    final rest = needRestock.length - names.length;
    final list = rest > 0 ? '${names.join(', ')}, dan $rest lainnya' : _joinNames(names);
    return (
      title: '${needRestock.length} barang perlu dikulak',
      body: '$list. Ketuk untuk buka daftar kulakan.',
    );
  }

  static String _joinNames(List<String> names) =>
      names.length <= 1 ? names.join() : '${names.sublist(0, names.length - 1).join(', ')} dan ${names.last}';

  Future<void> cancelDailyReminder() => _plugin.cancel(id: _dailyReminderId);

  Future<void> cancelAll() => _plugin.cancelAll();
}
