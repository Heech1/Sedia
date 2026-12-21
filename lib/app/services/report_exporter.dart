import '../core/utils/formatters.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/report_repository.dart';
import 'money_calculator.dart';

/// Menyusun isi file CSV laporan (baris dan kolom). Penulisan file dan
/// berbagi dikerjakan [ShareService], sehingga controller cukup memanggil.
class ReportExporter {
  ReportExporter(this._products, this._reports, this._categories);

  final ProductRepository _products;
  final ReportRepository _reports;
  final CategoryRepository _categories;

  /// Nama file dengan tanggal hari ini, mis. `sedia-stok-21-Des-2026.csv`.
  static String fileName(String prefix) =>
      '$prefix-${Formatters.date(DateTime.now()).replaceAll(' ', '-')}.csv';

  /// Stok per barang + baris total nilai persediaan dan potensi untung.
  Future<List<List<Object?>>> stockRows() async {
    final products = await _products.getAll();
    final categoryNames = {for (final c in await _categories.getAll()) c.id: c.name};
    var totalValue = 0.0;
    var totalProfit = 0.0;
    final rows = <List<Object?>>[
      [
        'Nama',
        'Barcode',
        'Kategori',
        'Satuan',
        'Stok',
        'Stok minimum',
        'Status',
        'Harga beli',
        'Harga jual',
        'Untung per satuan',
        'Nilai stok (harga beli)',
        'Potensi untung',
      ],
    ];
    for (final p in products) {
      final potential = p.stock * p.margin;
      totalValue += p.stockValue;
      totalProfit += potential;
      rows.add([
        p.name,
        p.barcode ?? '',
        categoryNames[p.categoryId] ?? '',
        p.unit,
        p.stock,
        p.minStock,
        p.status.label,
        p.buyPrice,
        p.sellPrice,
        p.margin,
        p.stockValue,
        potential,
      ]);
    }
    return rows
      ..add([])
      ..add(['Total nilai persediaan', ...List.filled(9, ''), totalValue])
      ..add(['Total potensi untung', ...List.filled(10, ''), totalProfit]);
  }

  /// Mutasi per baris beserta nilai uangnya + ringkasan keuangan di bawah.
  Future<List<List<Object?>>> movementRows(int days) async {
    final items = await _reports.pricedMovements(days);
    final total = items.fold<MovementMoney>(MovementMoney.zero, (sum, p) => sum + p.money);
    double? money(double value) => value == 0 ? null : value;
    return [
      [
        'Waktu',
        'Barang',
        'Jenis',
        'Alasan',
        'Jumlah',
        'Satuan',
        'Stok sebelum',
        'Stok sesudah',
        'Harga beli',
        'Harga jual',
        'Omzet',
        'Modal terjual',
        'Kerugian',
        'Dipakai sendiri',
        'Belanja kulakan',
        'Untung/rugi',
        'Catatan',
      ],
      for (final p in items)
        [
          Formatters.dateTime(p.movement.createdAt),
          p.movement.productName,
          p.movement.type.label,
          p.movement.reason.label,
          p.movement.quantity,
          p.movement.unit,
          p.movement.stockBefore,
          p.movement.stockAfter,
          p.buyPrice,
          p.sellPrice,
          money(p.money.revenue),
          money(p.money.cost),
          money(p.money.loss),
          money(p.money.ownUse),
          money(p.money.purchase),
          money(p.money.profit),
          p.movement.note ?? '',
        ],
      [],
      ['Ringkasan $days hari terakhir'],
      ['Omzet', total.revenue],
      ['Modal barang terjual', total.cost],
      ['Untung kotor', total.grossProfit],
      ['Kerugian (rusak, kedaluwarsa, selisih)', total.loss],
      ['Dipakai sendiri', total.ownUse],
      ['Untung bersih', total.profit],
      ['Belanja kulakan', total.purchase],
    ];
  }
}
