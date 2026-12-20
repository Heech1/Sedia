import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app/bindings/initial_binding.dart';
import 'app/sedia_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Cache offline ditangani sendiri oleh SQLite, jadi cache Firestore dimatikan
  // agar hanya ada satu sumber data lokal.
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);

  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';

  await InitialBinding.init();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const SediaApp());
}
