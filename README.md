# Sedia

**Selalu sedia, tak pernah kehabisan.**

Aplikasi Android untuk mencatat stok toko sembako. Proyek Tugas Akhir mata kuliah Pemrograman Sistem Mobile, Kelompok 11 Kelas C.

| Nama | NIM |
| --- | --- |
| Putra Adiansyah | 3337240016 |
| Muhammad Alfathan Ramadhan | 3337240009 |
| Abdulrouf Fitrah | 3337240024 |

## Status pengembangan

- [x] Fondasi proyek: Flutter + GetX (controller, binding, route per halaman), tema dan komponen UI dasar
- [x] Firebase: daftar, masuk, lupa kata sandi, masuk dengan Google, sesi tersimpan
- [x] Database lokal SQLite per akun, splash, onboarding, profil toko
- [x] Kategori barang: tambah, ubah, hapus, ikon dan warna, kategori bawaan
- [ ] Barang: daftar, pencarian, filter, detail, tambah/ubah/hapus, foto
- [ ] Catat stok masuk, keluar, dan koreksi beserta alasan, riwayat stok
- [ ] Scan barcode dengan kamera
- [ ] Beranda (ringkasan dan grafik), laporan omzet dan untung, ekspor CSV
- [ ] Daftar kulakan ke WhatsApp, notifikasi stok menipis dan pengingat harian
- [ ] Sinkronisasi offline-first ke Cloud Firestore

## Menjalankan

```
flutter pub get
flutter run
```

Butuh Flutter 3.x dan HP Android (atau emulator). File `android/key.properties` dan kunci rilis tidak ikut di repo, jadi build memakai kunci debug.
