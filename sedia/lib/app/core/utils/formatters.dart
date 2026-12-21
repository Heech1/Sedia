import 'package:intl/intl.dart';

/// Format angka, uang, dan tanggal dalam gaya Indonesia.
///
/// Semua tampilan angka di aplikasi melewati kelas ini agar konsisten.
abstract final class Formatters {
  static const String _locale = 'id_ID';

  static final NumberFormat _currency = NumberFormat.currency(
    locale: _locale,
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  static final NumberFormat _number = NumberFormat.decimalPattern(_locale);
  static final DateFormat _date = DateFormat('d MMM yyyy', _locale);
  static final DateFormat _dateShort = DateFormat('d MMM', _locale);
  static final DateFormat _dayName = DateFormat('E', _locale);
  static final DateFormat _time = DateFormat('HH.mm', _locale);

  /// `12500` → `Rp 12.500`
  static String currency(num value) => _currency.format(value);

  /// `18400000` → `Rp 18,4 jt` (untuk kartu ringkas).
  static String compactCurrency(num value) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    if (abs >= 1e9) return '${sign}Rp ${_trim(abs / 1e9)} M';
    if (abs >= 1e6) return '${sign}Rp ${_trim(abs / 1e6)} jt';
    if (abs >= 1e3) return '${sign}Rp ${_trim(abs / 1e3)} rb';
    return currency(value);
  }

  /// `12500` → `12.500`
  static String number(num value) => _number.format(value);

  /// Jumlah stok: bilangan bulat tanpa koma, desimal maks. 2 digit (`2,5`).
  static String quantity(num value) {
    if (value == value.roundToDouble()) return _number.format(value.round());
    return NumberFormat('#,##0.##', _locale).format(value);
  }

  /// `16 Des 2026`
  static String date(DateTime value) => _date.format(value);

  /// `16 Des`
  static String dateShort(DateTime value) => _dateShort.format(value);

  /// `Sen`, `Sel`, ...
  static String dayName(DateTime value) => _dayName.format(value);

  /// `14.30`
  static String time(DateTime value) => _time.format(value);

  /// `16 Des 2026, 14.30`
  static String dateTime(DateTime value) => '${date(value)}, ${time(value)}';

  /// Judul kelompok tanggal: "Hari ini", "Kemarin", atau tanggal lengkap.
  static String dayHeader(DateTime value, {DateTime? now}) {
    final today = _dayOnly(now ?? DateTime.now());
    final day = _dayOnly(value);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return date(value);
  }

  /// Sapaan berdasarkan jam.
  static String greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  /// Ubah teks input berformat (`12.500`) menjadi angka.
  static num? parseNumber(String? text) {
    if (text == null) return null;
    final cleaned = text.trim().replaceAll('.', '').replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return num.tryParse(cleaned);
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _trim(double v) {
    final fixed = v.toStringAsFixed(1);
    final text = fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
    return text.replaceAll('.', ',');
  }
}
