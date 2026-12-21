import 'package:flutter_test/flutter_test.dart';
import 'package:sedia/app/data/models/enums.dart';
import 'package:sedia/app/modules/products/controllers/product_list_controller.dart';

void main() {
  group('ProductFilter', () {
    test('bawaan: urut nama, tanpa badge, tidak menyaring barang', () {
      const filter = ProductFilter();
      expect(filter.sort, ProductSort.nameAsc);
      expect(filter.activeCount, 0);
      expect(filter.narrowsResults, isFalse);
    });

    test('urutan dihitung di badge tetapi tidak menyaring barang', () {
      const filter = ProductFilter(sort: ProductSort.stockAsc);
      expect(filter.activeCount, 1);
      expect(filter.narrowsResults, isFalse);
    });

    test('status dan kategori menyaring barang', () {
      const filter = ProductFilter(status: StockStatus.low, categoryId: 'c1');
      expect(filter.activeCount, 2);
      expect(filter.narrowsResults, isTrue);
      expect(filter.copyWith(status: () => null, categoryId: () => null), const ProductFilter());
    });
  });
}
