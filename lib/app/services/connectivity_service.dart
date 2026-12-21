import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Memantau status koneksi internet perangkat.
///
/// [isOnline] reaktif: banner offline dan sinkronisasi otomatis
/// cukup "mendengarkan" nilai ini.
class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  final RxBool isOnline = true.obs;

  Future<ConnectivityService> init() async {
    _update(await _connectivity.checkConnectivity());
    _subscription = _connectivity.onConnectivityChanged.listen(_update);
    return this;
  }

  void _update(List<ConnectivityResult> results) {
    isOnline.value = results.any((r) => r != ConnectivityResult.none);
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
