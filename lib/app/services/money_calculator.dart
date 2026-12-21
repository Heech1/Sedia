import '../data/models/enums.dart';
import '../data/models/stock_movement.dart';

/// Dampak uang dari mutasi stok, dinilai dari jenis dan alasannya.
///
/// | Mutasi                         | Dicatat sebagai                        |
/// |--------------------------------|----------------------------------------|
/// | Keluar · Terjual               | omzet (harga jual) + modal (harga beli)|
/// | Masuk · Retur pelanggan        | omzet dan modal berkurang              |
/// | Keluar · Rusak/Kedaluwarsa/Lain| kerugian (harga beli)                  |
/// | Keluar · Dipakai sendiri       | dipakai sendiri (harga beli)           |
/// | Koreksi                        | selisih × harga beli (kurang = rugi)   |
/// | Masuk · Kulakan                | belanja kulakan (uang keluar)          |
/// | Stok awal, Masuk · Lainnya     | tidak memengaruhi uang                 |
///
/// Untung = omzet − modal − kerugian − dipakai sendiri: setiap barang yang
/// keluar tanpa dibayar mengurangi untung toko.
class MovementMoney {
  const MovementMoney({this.revenue = 0, this.cost = 0, this.loss = 0, this.ownUse = 0, this.purchase = 0});

  /// Omzet penjualan (dikurangi retur).
  final double revenue;

  /// Modal (harga beli) barang yang terjual.
  final double cost;

  /// Nilai barang rusak, kedaluwarsa, hilang, atau selisih koreksi.
  /// Bisa negatif bila hitung ulang menemukan stok lebih.
  final double loss;

  /// Nilai modal barang yang dipakai sendiri oleh pemilik.
  final double ownUse;

  /// Uang yang keluar untuk kulakan.
  final double purchase;

  static const zero = MovementMoney();

  double get grossProfit => revenue - cost;

  double get profit => revenue - cost - loss - ownUse;

  MovementMoney operator +(MovementMoney other) => MovementMoney(
    revenue: revenue + other.revenue,
    cost: cost + other.cost,
    loss: loss + other.loss,
    ownUse: ownUse + other.ownUse,
    purchase: purchase + other.purchase,
  );

  /// Nilai satu mutasi dengan harga beli [buy] dan harga jual [sell].
  static MovementMoney of(StockMovement m, {required int buy, required int sell}) {
    final qty = m.quantity;
    return switch (m.type) {
      MovementType.initial => zero,
      MovementType.adjust => MovementMoney(loss: -m.delta * buy),
      MovementType.stockIn => switch (m.reason) {
        MovementReason.restock => MovementMoney(purchase: qty * buy),
        MovementReason.customerReturn => MovementMoney(revenue: -qty * sell, cost: -qty * buy),
        _ => zero,
      },
      MovementType.stockOut => switch (m.reason) {
        MovementReason.sold => MovementMoney(revenue: qty * sell, cost: qty * buy),
        MovementReason.ownUse => MovementMoney(ownUse: qty * buy),
        _ => MovementMoney(loss: qty * buy),
      },
    };
  }
}
