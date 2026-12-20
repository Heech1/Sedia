import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sedia/app/core/utils/formatters.dart';
import 'package:sedia/app/core/utils/validators.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), 'Email wajib diisi');
      expect(Validators.email('toko@'), isNotNull);
      expect(Validators.email('siti@toko.id'), isNull);
    });

    test('password minimal 8 karakter', () {
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('12345678'), isNull);
    });

    test('konfirmasi password harus sama', () {
      final validator = Validators.confirmPassword(() => 'rahasia123');
      expect(validator('rahasia12'), 'Kata sandi tidak sama');
      expect(validator('rahasia123'), isNull);
    });

    test('barcode opsional tetapi formatnya dicek', () {
      expect(Validators.barcode(''), isNull);
      expect(Validators.barcode('12'), isNotNull);
      expect(Validators.barcode('8991234567890'), isNull);
    });

    test('angka tidak boleh negatif dan menerima format ribuan', () {
      expect(Validators.nonNegative('-5'), isNotNull);
      expect(Validators.nonNegative('abc'), isNotNull);
      expect(Validators.nonNegative('12.500'), isNull);
      expect(Validators.positive('0'), isNotNull);
    });
  });

  group('Formatters', () {
    test('parseNumber membaca format Indonesia', () {
      expect(Formatters.parseNumber('12.500'), 12500);
      expect(Formatters.parseNumber('2,5'), 2.5);
      expect(Formatters.parseNumber(''), isNull);
    });

    test('quantity tanpa desimal berlebih', () {
      expect(Formatters.quantity(12), '12');
      expect(Formatters.quantity(2.5), '2,5');
      expect(Formatters.quantity(1500), '1.500');
    });

    test('compactCurrency', () {
      expect(Formatters.compactCurrency(18400000), 'Rp 18,4 jt');
    });

    test('dayHeader', () {
      final now = DateTime(2026, 12, 16, 10);
      expect(Formatters.dayHeader(DateTime(2026, 12, 16, 8), now: now), 'Hari ini');
      expect(Formatters.dayHeader(DateTime(2026, 12, 15, 23), now: now), 'Kemarin');
    });

    test('greeting sesuai jam', () {
      expect(Formatters.greeting(now: DateTime(2026, 1, 1, 7)), 'Selamat pagi');
      expect(Formatters.greeting(now: DateTime(2026, 1, 1, 20)), 'Selamat malam');
    });
  });
}
