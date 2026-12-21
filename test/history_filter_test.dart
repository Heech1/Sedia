import 'package:flutter_test/flutter_test.dart';
import 'package:sedia/app/data/models/enums.dart';
import 'package:sedia/app/modules/movements/controllers/movement_history_controller.dart';

void main() {
  group('HistoryFilter', () {
    test('bawaan: 7 hari, semua jenis, semua kategori, tanpa badge', () {
      const filter = HistoryFilter();
      expect(filter.range, HistoryRange.week);
      expect(filter.type, isNull);
      expect(filter.categoryId, isNull);
      expect(filter.activeCount, 0);
    });

    test('activeCount menghitung filter yang diubah dari bawaan', () {
      const filter = HistoryFilter(type: MovementType.stockOut, range: HistoryRange.month, categoryId: 'c1');
      expect(filter.activeCount, 3);
    });

    test('copyWith bisa mengosongkan jenis dan kategori', () {
      const filter = HistoryFilter(type: MovementType.stockIn, categoryId: 'c1');
      final cleared = filter.copyWith(type: () => null, categoryId: () => null);
      expect(cleared, const HistoryFilter());
      expect(filter.copyWith(range: HistoryRange.all).type, MovementType.stockIn);
    });
  });
}
