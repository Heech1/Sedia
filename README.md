# Sedia

**Selalu sedia, tak pernah kehabisan.**

Sedia adalah aplikasi Android untuk mencatat stok toko sembako dan grosir kecil. Pemilik toko bisa mencatat barang masuk dan keluar dengan scan barcode. Aplikasi memberi peringatan saat stok menipis dan menyusun daftar kulakan yang bisa langsung dikirim ke WhatsApp. Semua fitur inti tetap jalan tanpa internet.

Proyek Tugas Akhir mata kuliah Pemrograman Sistem Mobile, Kelompok 11 Kelas C.

| Nama | NIM |
| --- | --- |
| Putra Adiansyah | 3337240016 |
| Muhammad Alfathan Ramadhan | 3337240009 |
| Abdulrouf Fitrah | 3337240024 |

## Unduh aplikasi

**[Unduh APK Sedia (Android 7.0+)](https://github.com/Heech1/Sedia/releases/latest/download/Sedia.apk)**, atau lihat semua versi di halaman [Releases](https://github.com/Heech1/Sedia/releases).

Setelah diunduh, buka file APK lalu izinkan "Instal dari sumber tidak dikenal" bila diminta.

## Fitur

- **Akun toko**: daftar, masuk, dan lupa kata sandi (Firebase Auth). Sesi tetap tersimpan setelah aplikasi ditutup.
- **Barang (CRUD)**: nama, barcode, kategori, satuan, harga beli/jual, stok minimum, foto, dan catatan. Dilengkapi pencarian, filter kategori/status, dan pengurutan.
- **Kategori (CRUD)**: ikon dan warna. Saat akun baru dibuat, kategori sembako bawaan langsung terisi.
- **Mutasi stok**: masuk, keluar, dan penyesuaian, lengkap dengan alasan dan pratinjau "stok sebelum → sesudah". Stok tidak bisa minus.
- **Scan barcode** dengan kamera, plus senter dan input manual.
- **Notifikasi**: peringatan saat stok menipis, plus pengingat harian yang jamnya bisa diatur.
- **Beranda**: nilai persediaan, grafik arus stok 7 hari, barang yang perlu dikulak, barang paling laku, dan kesehatan stok per kategori.
- **Laporan**: ringkasan 7 atau 30 hari, ekspor CSV (stok dan riwayat mutasi).
- **Daftar kulakan**: disusun otomatis dari barang menipis, lalu dikirim ke WhatsApp.
- **Offline-first**: data tersimpan di SQLite dan disinkronkan ke Cloud Firestore saat online.

## Teknologi

| Kebutuhan | Paket |
| --- | --- |
| State management, routing, DI | `get` (GetX) |
| Backend | `firebase_auth`, `cloud_firestore` |
| Penyimpanan lokal | `sqflite`, `shared_preferences` |
| Fitur perangkat | `mobile_scanner` (kamera/barcode), `flutter_local_notifications`, `image_picker` |
| Lainnya | `connectivity_plus`, `share_plus`, `csv`, `intl`, `lucide_icons_flutter` |

## Arsitektur

```
View (widget)  →  Controller (GetX)  →  Repository  →  LocalSource (SQLite)
                                                    ↘  SyncService  ⇄  Firestore
```

- **View** hanya menampilkan state dan meneruskan aksi ke controller. View tidak berisi logika bisnis.
- **Controller** menyimpan state layar (`Rx`, `StateMixin` untuk loading/empty/error) dan memanggil repository.
- **Repository** adalah satu pintu untuk data: validasi, transaksi SQLite, dan aturan stok (`StockCalculator`).
- **SyncService** mengirim baris berstatus `pending` ke Firestore, lalu menarik perubahan terbaru dengan aturan *last-write-wins*.

```
lib/
├── main.dart
└── app/
    ├── bindings/        # dependensi global (InitialBinding)
    ├── core/            # tema, konstanta, utilitas, error
    ├── data/
    │   ├── models/
    │   ├── datasources/ # local (SQLite) & remote (Firestore)
    │   └── repositories/
    ├── services/        # auth, sync, notifikasi, share, gambar, dll.
    ├── widgets/         # komponen UI yang dipakai ulang
    ├── modules/         # satu folder per fitur: bindings/controllers/views/widgets
    └── routes/          # nama route & daftar GetPage
```

## Menjalankan proyek

Kebutuhan: Flutter 3.38 atau lebih baru (Dart 3.10+) dan perangkat/emulator Android API 24 ke atas.

1. Pasang dependensi:
   ```powershell
   flutter pub get
   ```
2. Firebase sudah terhubung ke proyek `sedia-kelompok11c` (`lib/firebase_options.dart` dan `android/app/google-services.json`). Login Email/Password, Cloud Firestore, dan aturan keamanan sudah aktif. Untuk menerapkan ulang konfigurasi dari `firebase.json`:
   ```powershell
   firebase deploy --only firestore:rules,auth
   ```
3. Jalankan aplikasi:
   ```powershell
   flutter run
   ```

## Pengujian

```powershell
flutter analyze
flutter test
```

Unit test mencakup aturan stok (`StockCalculator`), validator, formatter, serialisasi model, dan widget dasar.

## Build APK

```powershell
flutter build apk --release
```

Hasil build ada di `build/app/outputs/flutter-apk/app-release.apk`.

### Kunci rilis

APK di halaman Releases ditandatangani dengan kunci rilis milik tim. Sidik jari kunci itu terdaftar
di Firebase, jadi semua fitur, termasuk **Masuk dengan Google**, berfungsi di HP mana pun.

Kunci rilis (`android/key.properties` dan `android/app/sedia-release.jks`) sengaja tidak disertakan
di repositori. Build dari kode sumber tetap berhasil dengan kunci debug dan semua fitur berjalan,
kecuali Masuk dengan Google. Gunakan daftar/masuk dengan email, atau pasang APK dari Releases.

## Penggunaan AI

Sebagian kode dan dokumentasi proyek ini dibuat dengan bantuan Claude (Anthropic) sebagai asisten pemrograman. Seluruh kode sudah ditinjau, diuji, dan dipahami oleh anggota kelompok. Rinciannya dicantumkan di laporan.
