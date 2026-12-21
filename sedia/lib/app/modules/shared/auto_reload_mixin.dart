import 'dart:async';

import 'package:get/get.dart';

import '../../core/utils/debouncer.dart';

/// Memuat ulang data halaman secara otomatis saat tabel lokal berubah
/// (dari HP ini maupun hasil sinkron), lalu berhenti saat controller ditutup.
///
/// Perubahan beruntun (mis. simpan barang + catat mutasi sekaligus)
/// dirapatkan menjadi satu kali muat ulang.
mixin AutoReloadMixin on GetxController {
  final List<StreamSubscription<String>> _reloadSubs = [];
  final Debouncer _reloadDebouncer = Debouncer(const Duration(milliseconds: 250));

  /// Panggil di `onInit`: setiap perubahan di salah satu [streams] menjalankan [reload].
  void reloadOn(Iterable<Stream<String>> streams, Future<void> Function() reload) {
    for (final stream in streams) {
      _reloadSubs.add(stream.listen((_) => _reloadDebouncer.run(reload)));
    }
  }

  @override
  void onClose() {
    _reloadDebouncer.dispose();
    for (final sub in _reloadSubs) {
      sub.cancel();
    }
    super.onClose();
  }
}
