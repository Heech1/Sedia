import 'dart:async';

import 'package:flutter/foundation.dart';

/// Menunda eksekusi aksi sampai input berhenti selama [delay].
///
/// Contoh: pencarian barang tidak dijalankan di setiap ketukan huruf.
class Debouncer {
  Debouncer(this.delay);

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() => _timer?.cancel();
}
