import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../data/datasources/local/app_database.dart';
import '../data/datasources/local/category_local_source.dart';
import '../data/datasources/local/movement_local_source.dart';
import '../data/datasources/local/product_local_source.dart';
import '../data/datasources/remote/firestore_remote_source.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/movement_repository.dart';
import '../data/repositories/product_repository.dart';
import '../services/auth_service.dart';
import '../services/connectivity_service.dart';
import '../services/image_service.dart';
import '../services/preferences_service.dart';

/// Mendaftarkan seluruh dependensi global (permanen selama aplikasi hidup).
///
/// Urutan: service dasar → data source → repository → service akun.
/// Dependensi per halaman didaftarkan di binding modulnya.
abstract final class InitialBinding {
  static Future<void> init() async {
    // Service yang perlu inisialisasi async.
    await Get.putAsync(() => PreferencesService().init(), permanent: true);
    await Get.putAsync(() => ConnectivityService().init(), permanent: true);

    // Data source.
    final database = Get.put(AppDatabase(), permanent: true);
    final categoryLocal = Get.put(CategoryLocalSource(database), permanent: true);
    final productLocal = Get.put(ProductLocalSource(database), permanent: true);
    final movementLocal = Get.put(MovementLocalSource(database), permanent: true);
    final remote = Get.put(FirestoreRemoteSource(FirebaseFirestore.instance), permanent: true);

    // Repository.
    final categories = Get.put(CategoryRepository(database, categoryLocal), permanent: true);
    Get
      ..put(ProductRepository(database, productLocal, movementLocal), permanent: true)
      ..put(MovementRepository(database, movementLocal, productLocal), permanent: true);

    // Service akun.
    Get
      ..put(
        AuthService(
          auth: FirebaseAuth.instance,
          remote: remote,
          preferences: Get.find(),
          database: database,
          categories: categories,
        ),
        permanent: true,
      )
      ..put(ImageService(), permanent: true);
  }
}
