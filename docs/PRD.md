# PRD — Sedia

> **Sedia** — *Selalu sedia, tak pernah kehabisan.*
> Aplikasi manajemen stok untuk pemilik toko sembako dan grosir kecil.

| | |
|---|---|
| **Mata kuliah** | Pemrograman Sistem Mobile — Tugas Akhir (UAS) |
| **Kelompok** | 11 — Kelas C |
| **Anggota** | Putra Adiansyah (3337240016) · Muhammad Alfathan Ramadhan (3337240009) · Abdulrouf Fitrah (3337240024) |
| **Tema** | Manajemen Stok Kecil (tema terdaftar & disetujui) |
| **Target pengguna** | Pemilik toko sembako / grosir kecil |
| **Platform** | Android (APK rilis) — Flutter 3.47 · Dart 3.13 |
| **Versi dokumen** | 1.0 — 16 Desember 2026 |
| **Target demo** | Pertemuan 16 (± 23 Desember 2026) |

---

## 1. Ringkasan

Sedia membantu pemilik toko sembako mencatat **barang masuk dan keluar**, mengetahui **stok saat ini** secara akurat, dan **diingatkan sebelum barang laris habis**. Pemilik cukup **memindai barcode** kemasan untuk mencatat mutasi dalam hitungan detik. Data tersimpan di HP sehingga **tetap bisa dipakai tanpa internet**, lalu otomatis **disinkronkan ke cloud** (Firebase) saat online.

## 2. Latar belakang & masalah

Toko sembako menjual ratusan jenis barang dengan perputaran cepat (beras, minyak, gula, telur, mi instan, gas, dll.). Di lapangan, pencatatan stok umumnya:

1. **Manual di buku tulis** atau sekadar diingat — sering lupa dicatat, sulit dicari, mudah hilang.
2. **Baru sadar barang habis saat pembeli datang** — penjualan hilang dan pelanggan pindah ke toko lain.
3. **Tidak tahu nilai modal yang tertahan** di stok dan barang mana yang paling laku.
4. **Kulakan (belanja ke grosir/supplier) tanpa daftar** — ada yang terlewat, ada yang dibeli berlebihan.
5. **Sinyal internet di toko tidak selalu stabil**, sehingga aplikasi yang wajib online tidak praktis.

**Solusi Sedia:** pencatatan mutasi berbasis scan barcode, peringatan stok menipis otomatis, daftar kulakan siap kirim ke supplier, laporan ringkas, dan mode offline.

## 3. Pengguna sasaran

**Persona utama — Bu Siti, 42 tahun, pemilik toko sembako di Serang.**
- Mengelola ±150 jenis barang, dibantu 1 karyawan.
- Memakai HP Android kelas menengah, terbiasa dengan WhatsApp, tidak terbiasa aplikasi rumit.
- **Kebutuhan:** cepat mencatat, tahu barang apa yang harus dibeli, tidak ribet.
- **Frustrasi:** lupa catat, kehabisan gas/beras saat ramai, kulakan kelupaan.

**Implikasi desain:** teks dan tombol besar, bahasa Indonesia sehari-hari, aksi utama maksimal 2–3 ketukan, angka dan status stok terbaca sekilas.

## 4. Tujuan & ukuran keberhasilan

| Tujuan | Ukuran keberhasilan (saat demo) |
|---|---|
| Mencatat mutasi dengan cepat | Scan barcode → simpan mutasi ≤ 3 ketukan, ≤ 10 detik |
| Mencegah kehabisan barang | Notifikasi muncul saat stok ≤ stok minimum |
| Tetap jalan tanpa internet | Mode pesawat: daftar barang, detail, dan catat mutasi tetap berfungsi; tersinkron saat online kembali |
| Aplikasi stabil | Tidak ada crash pada alur demo; setiap layar punya keadaan loading/kosong/error |
| Nilai rubrik maksimal | Semua ketentuan teknis wajib terpenuhi (lihat §9) + fitur nilai tambah |

## 5. Ruang lingkup

Prioritas: **P0** = wajib (syarat tugas & fitur inti tema), **P1** = nilai tambah utama (dikerjakan setelah P0 stabil), **P2** = jika waktu cukup.

### 5.1 Dalam lingkup

| ID | Fitur | Prioritas |
|---|---|---|
| F01 | Autentikasi: daftar, masuk, lupa kata sandi, keluar; sesi bertahan | P0 |
| F02 | Manajemen barang (CRUD): nama, barcode, kategori, satuan, harga beli/jual, stok, stok minimum, catatan | P0 |
| F03 | Manajemen kategori (CRUD) dengan kategori bawaan sembako | P0 |
| F04 | Mutasi stok: barang masuk, keluar, penyesuaian (stock opname) + alasan | P0 |
| F05 | Riwayat mutasi dengan filter jenis & rentang tanggal | P0 |
| F06 | Scan barcode untuk mencari barang / mengisi form / mutasi cepat | P0 |
| F07 | Notifikasi stok menipis (lokal, terpicu saat stok ≤ minimum) | P0 |
| F08 | Penyimpanan lokal SQLite + sinkronisasi Firestore (offline-first) | P0 |
| F09 | Dashboard: ringkasan stok, barang menipis, aktivitas terbaru | P0 |
| F10 | Pencarian, filter kategori, dan urutkan daftar barang | P0 |
| F11 | Laporan: grafik masuk vs keluar (7/30 hari), nilai persediaan, barang terlaris | P1 |
| F12 | Ekspor laporan/riwayat ke CSV & bagikan | P1 |
| F13 | **Daftar Kulakan**: daftar otomatis barang menipis + saran jumlah beli, bagikan ke WhatsApp supplier | P1 |
| F14 | Foto barang dari kamera/galeri | P1 |
| F15 | Pengingat harian terjadwal (mis. 07.00: "3 barang perlu dikulak") | P1 |
| F16 | Onboarding 3 layar untuk pengguna baru | P1 |
| F17 | Profil toko & pengaturan (nama toko, ambang notifikasi, jam pengingat) | P1 |
| F18 | Mode gelap | P2 |
| F19 | Tanggal kedaluwarsa barang + pengingat | P2 |
| F20 | Masuk dengan Google | P2 |

### 5.2 Di luar lingkup

- Kasir/penjualan (POS) dan pembayaran.
- Multi-toko dan multi-pengguna per toko (satu akun = satu toko).
- Versi iOS/Web.
- Cetak struk/label barcode.

## 6. Kebutuhan fungsional (user story & kriteria penerimaan)

### F01 — Autentikasi
- *Sebagai pemilik toko, saya ingin mendaftar dan masuk agar data toko saya aman dan tersimpan di akun saya.*
- **Kriteria:**
  - Daftar: nama pemilik, nama toko, email, kata sandi (≥ 8 karakter), konfirmasi kata sandi.
  - Masuk: email + kata sandi; tombol tampilkan/sembunyikan kata sandi.
  - Lupa kata sandi: kirim email reset via Firebase Auth.
  - **Sesi bertahan**: setelah aplikasi ditutup dan dibuka lagi, pengguna langsung ke Beranda tanpa login ulang.
  - Pesan error Firebase diterjemahkan ke bahasa Indonesia yang ramah (mis. "Email atau kata sandi salah").
  - Keluar: konfirmasi; jika masih ada data belum tersinkron, tampilkan peringatan.

### F02 — Manajemen barang
- *Sebagai pemilik toko, saya ingin menambah, melihat, mengubah, dan menghapus data barang.*
- **Kriteria:**
  - Field: nama*, barcode (opsional, unik), kategori*, satuan* (pcs, kg, liter, karung, dus, pak, renteng, tabung), harga beli*, harga jual*, stok awal*, stok minimum*, catatan, foto (P1).
  - Barcode dapat diisi lewat tombol scan.
  - Stok **tidak** diubah langsung di form edit setelah barang dibuat; perubahan stok wajib lewat mutasi (agar riwayat akurat). Stok awal tercatat sebagai mutasi "Stok awal".
  - Hapus: dialog konfirmasi; data dihapus secara *soft delete* agar riwayat mutasi tetap utuh.
  - Detail barang menampilkan stok, status (Aman / Menipis / Habis), margin, nilai stok, dan 10 mutasi terakhir.

### F03 — Kategori
- Kategori bawaan saat akun baru: Beras & Biji-bijian, Minyak & Mentega, Gula & Pemanis, Bumbu Dapur, Mi & Makanan Instan, Minuman, Telur & Susu, Rokok, Gas & Kebutuhan Rumah, Lainnya.
- Tambah/ubah/hapus kategori; kategori yang masih dipakai tidak dapat dihapus (tampilkan alasan).

### F04 — Mutasi stok
- *Sebagai pemilik toko, saya ingin mencatat barang masuk dan keluar agar stok selalu akurat.*
- **Kriteria:**
  - Jenis: **Masuk** (alasan: kulakan, retur pelanggan, lainnya), **Keluar** (alasan: terjual, rusak, kedaluwarsa, dipakai sendiri, lainnya), **Penyesuaian** (isi stok fisik hasil hitung; selisih dihitung otomatis).
  - Jumlah > 0; untuk Keluar, jumlah ≤ stok saat ini.
  - Mutasi menyimpan `stokSebelum` dan `stokSesudah`.
  - Stok barang dan catatan mutasi disimpan dalam **satu transaksi** (lokal) dan **satu batch** (Firestore).
  - Setelah simpan: snackbar sukses + umpan balik getar ringan; jika stok menjadi ≤ minimum → notifikasi.

### F05 — Riwayat mutasi
- Daftar dikelompokkan per tanggal ("Hari ini", "Kemarin", "12 Des 2026").
- Filter: jenis (semua/masuk/keluar/penyesuaian), rentang tanggal, barang.
- Ketuk item → detail mutasi.

### F06 — Scan barcode
- Kamera terbuka dengan bingkai pemindai, senter, dan input manual (cadangan untuk emulator).
- Barcode ditemukan → *bottom sheet* aksi cepat: **+ Masuk**, **− Keluar**, **Lihat detail**.
- Barcode tidak ditemukan → tawarkan "Tambah barang baru dengan barcode ini".
- Izin kamera ditolak → tampilkan penjelasan dan tombol buka pengaturan.

### F07 — Notifikasi stok menipis
- Terpicu setiap kali mutasi membuat stok ≤ stok minimum (tidak berulang untuk barang yang sama sampai stok naik lagi di atas minimum).
- Ketuk notifikasi → buka detail barang.
- Meminta izin notifikasi (Android 13+) dengan penjelasan sebelumnya.

### F08 — Offline-first & sinkronisasi
- Semua data dibaca dari **SQLite** → aplikasi langsung tampil, tetap jalan tanpa internet.
- Setiap perubahan disimpan lokal dengan status `pending`, lalu dikirim ke **Firestore** saat online.
- Saat login / kembali online / tarik-untuk-segarkan: ambil perubahan dari Firestore dan gabungkan ke lokal.
- Banner "Mode offline — perubahan akan disinkronkan otomatis" saat tidak ada koneksi; indikator status sinkron di Profil.

### F09 — Dashboard (Beranda)
- Sapaan + nama toko.
- Kartu ringkasan: total jenis barang, barang menipis, barang habis, nilai persediaan.
- Daftar "Perlu dikulak" (maks. 5) + tombol lihat semua.
- Aktivitas terbaru (5 mutasi terakhir).
- Aksi cepat: Scan, Barang masuk, Barang keluar, Tambah barang.

### F10 — Daftar barang
- Pencarian *real-time* (debounce 300 ms) berdasarkan nama/barcode.
- Filter chip kategori + filter status (semua/menipis/habis).
- Urutkan: nama A–Z, stok paling sedikit, terbaru diubah.
- Tarik untuk menyegarkan (sinkronisasi).

### F11–F13 — Laporan, ekspor, Daftar Kulakan (P1)
- Laporan: grafik batang masuk vs keluar per hari (7/30 hari), nilai persediaan (Σ stok × harga beli), potensi laba (Σ stok × (harga jual − harga beli)), 5 barang paling banyak keluar.
- Ekspor CSV (data barang / riwayat mutasi) → bagikan via `share_plus`.
- Daftar Kulakan: barang dengan stok ≤ minimum, saran beli = `(minimum × 2) − stok` (dapat diubah), centang barang, **bagikan sebagai teks ke WhatsApp**.

## 7. Halaman & navigasi

Navigasi utama memakai **bottom navigation 4 tab + tombol Scan di tengah**.

| # | Halaman | Route | Isi |
|---|---|---|---|
| 1 | Splash | `/splash` | Logo, cek sesi → onboarding / login / beranda |
| 2 | Onboarding | `/onboarding` | 3 slide perkenalan (P1) |
| 3 | Masuk | `/login` | Form login |
| 4 | Daftar | `/register` | Form registrasi |
| 5 | Lupa kata sandi | `/forgot-password` | Form email reset |
| 6 | Shell (tab) | `/home` | Wadah bottom nav |
| 6a | ├ Beranda | tab | Dashboard |
| 6b | ├ Barang | tab | Daftar barang + cari/filter |
| 6c | ├ Riwayat | tab | Riwayat mutasi |
| 6d | └ Profil | tab | Profil toko, pengaturan, sinkron, keluar |
| 7 | Detail barang | `/products/:id` | Info, status, mutasi terakhir |
| 8 | Form barang | `/products/form` | Tambah/ubah barang |
| 9 | Scan barcode | `/scanner` | Kamera pemindai |
| 10 | Form mutasi | `/movements/form` | Masuk / keluar / penyesuaian |
| 11 | Detail mutasi | `/movements/:id` | Rincian satu mutasi |
| 12 | Kategori | `/categories` | CRUD kategori |
| 13 | Laporan | `/reports` | Grafik & ringkasan (P1) |
| 14 | Daftar Kulakan | `/restock` | Daftar belanja (P1) |
| 15 | Pengaturan notifikasi | `/settings/notifications` | Ambang & jam pengingat (P1) |
| 16 | Tentang aplikasi | `/about` | Versi, tim, atribusi |

> Syarat minimal 5 halaman fungsional terpenuhi oleh halaman P0 saja (1, 3–12).

### Alur utama (untuk video demo)
1. Buka aplikasi → Splash → **Daftar** akun & nama toko → Beranda (kategori bawaan sudah ada).
2. **Tambah barang** "Beras Rojolele 5 kg" → scan barcode → isi harga & stok minimum 5 → simpan.
3. Beranda → **Scan** → barcode beras → **− Keluar** 4 → stok jadi 3 → **notifikasi stok menipis** muncul.
4. Buka **Daftar Kulakan** → bagikan ke WhatsApp.
5. Nyalakan **mode pesawat** → catat barang masuk → tetap berhasil (banner offline) → matikan mode pesawat → tersinkron.
6. Tutup aplikasi → buka lagi → **langsung masuk** (sesi bertahan).
7. **Laporan** → grafik & ekspor CSV.

## 8. Kebutuhan non-fungsional

| Aspek | Ketentuan |
|---|---|
| Performa | Buka aplikasi (cold start) < 3 detik; daftar barang tetap mulus untuk 500+ item (`ListView.builder`) |
| Offline | Seluruh fitur P0 kecuali daftar/masuk & lupa kata sandi berjalan tanpa internet |
| Keamanan | Firestore Security Rules: pengguna hanya bisa membaca/menulis `users/{uid}` miliknya; tidak ada kunci rahasia di kode selain konfigurasi Firebase standar |
| Aksesibilitas | Target sentuh ≥ 48 dp, kontras teks memenuhi WCAG AA, label semantik untuk ikon |
| Bahasa & format | Bahasa Indonesia; mata uang `Rp 12.500`; tanggal `16 Des 2026` (paket `intl`, locale `id_ID`) |
| Font | Dibundel sebagai aset (bukan diunduh saat runtime) agar tampilan konsisten saat offline |
| Kompatibilitas | Android 7.0 (API 24) ke atas |

## 9. Pemenuhan ketentuan teknis wajib

| Ketentuan (brief) | Implementasi di Sedia |
|---|---|
| Flutter & Dart, APK rilis | Flutter 3.47 / Dart 3.13; `flutter build apk --release` |
| GetX (controller, binding, route) | `GetMaterialApp` + `GetPage` per modul, satu `Binding` per halaman, controller `GetxController`, layanan global `GetxService` |
| Data jarak jauh + 1 alur CRUD lengkap | **Cloud Firestore**: CRUD barang & kategori, create mutasi |
| Penyimpanan lokal, fitur inti tanpa koneksi | **SQLite (`sqflite`)** sebagai sumber data utama + antrean sinkron; `shared_preferences` untuk pengaturan |
| Autentikasi, sesi bertahan | **Firebase Auth** (email & kata sandi); cek `currentUser` di Splash |
| Minimal 1 fitur perangkat | **Kamera (scan barcode)** + **notifikasi lokal** + kamera foto barang (P1) |
| ≥ 5 halaman, navigasi terstruktur, validasi form, state loading/kosong/gagal | 16 halaman, named routes, `Form` + validator terpusat, `StateMixin` GetX + widget state bersama |
| Struktur folder model/controller/view/service, tanpa logika bisnis di view | Lihat §10.2; view hanya menampilkan & meneruskan aksi ke controller |

## 10. Arsitektur

### 10.1 Lapisan

```
View (widget)  ──aksi──▶  Controller (GetxController)  ──▶  Repository  ──▶  LocalDataSource (SQLite)
     ▲                         │  state Rx / StateMixin           │       └▶  RemoteDataSource (Firestore)
     └──────── Obx / obx ──────┘                                  └──▶  SyncService (antrean pending)
```

- **View**: hanya UI. Membaca state lewat `Obx`/`controller.obx(...)`, memanggil method controller. Tidak ada query, perhitungan bisnis, atau panggilan Firebase.
- **Controller**: state halaman, validasi alur, memanggil repository, navigasi, menampilkan snackbar/dialog lewat helper.
- **Repository**: satu pintu data per entitas; menggabungkan lokal + remote; aturan bisnis stok (hitung stok sesudah, cegah stok negatif) di **`StockService`** murni agar mudah diuji.
- **Data source**: `LocalDatabase` (sqflite) dan `FirestoreDataSource`.
- **Service global (`GetxService`)**: `AuthService`, `ConnectivityService`, `SyncService`, `NotificationService`, `PreferencesService`.

### 10.2 Struktur folder

```
sedia/
├── lib/
│   ├── main.dart                      # bootstrap: Firebase, services, GetMaterialApp
│   ├── firebase_options.dart          # hasil flutterfire configure
│   └── app/
│       ├── bindings/
│       │   └── initial_binding.dart   # registrasi service & repository global
│       ├── core/
│       │   ├── constants/             # app_constants, db_constants, firestore_paths
│       │   ├── theme/                 # app_colors, app_typography, app_spacing, app_theme
│       │   ├── utils/                 # validators, formatters, debouncer, id_generator
│       │   ├── extensions/            # context, num, datetime, string
│       │   └── errors/                # app_exception, failure mapper (Firebase → pesan ID)
│       ├── data/
│       │   ├── models/                # user_profile, product, category, stock_movement, enums
│       │   ├── datasources/
│       │   │   ├── local/             # app_database, product_local, category_local, movement_local
│       │   │   └── remote/            # firestore_product, firestore_category, firestore_movement
│       │   └── repositories/          # auth_, product_, category_, movement_, report_repository
│       ├── services/                  # auth, connectivity, sync, notification, preferences,
│       │                              # stock_service, csv_export, image_service
│       ├── modules/                   # satu folder per fitur
│       │   ├── splash/                # bindings/ controllers/ views/
│       │   ├── onboarding/
│       │   ├── auth/                  # login, register, forgot_password
│       │   ├── home/                  # shell + bottom nav
│       │   ├── dashboard/
│       │   ├── products/              # list, detail, form  (+ widgets/ khusus modul)
│       │   ├── scanner/
│       │   ├── movements/             # form, history, detail
│       │   ├── categories/
│       │   ├── reports/
│       │   ├── restock/
│       │   ├── profile/               # profil, pengaturan notifikasi
│       │   └── about/
│       ├── routes/
│       │   ├── app_routes.dart        # konstanta nama route
│       │   └── app_pages.dart         # daftar GetPage + binding
│       └── widgets/                   # komponen bersama (lihat 10.4)
├── assets/                            # fonts/, images/, illustrations/, icon/
├── test/                              # unit & widget test (cermin struktur lib/)
├── docs/                              # PRD.md, DESIGN.md, skema, screenshot
├── firestore.rules
└── README.md
```

Setiap modul berpola sama:
```
modules/products/
├── bindings/product_list_binding.dart
├── controllers/product_list_controller.dart
├── views/product_list_view.dart
└── widgets/product_filter_bar.dart     # widget khusus modul ini saja
```

### 10.3 Konvensi GetX
- Route didaftarkan di `app_pages.dart`; navigasi selalu via `Get.toNamed(Routes.xxx, arguments: ...)`.
- Controller didaftarkan di Binding dengan `Get.lazyPut`; service global di `InitialBinding` dengan `Get.put(permanent: true)` / `Get.putAsync`.
- Halaman berbasis data memakai **`StateMixin<T>`** → `change(data, status: RxStatus.success()/empty()/error()/loading())`, ditampilkan dengan `controller.obx(onLoading:, onEmpty:, onError:)` memakai widget state bersama.
- Form memakai `GlobalKey<FormState>` + `TextEditingController` yang di-*dispose* di `onClose()`.
- Repository mengekspos `Stream` (perubahan data lokal) sehingga Dashboard, Daftar Barang, dan Detail ikut ter-update otomatis setelah mutasi.

### 10.4 Komponen UI bersama (reusable) — `lib/app/widgets/`
`AppButton` (primary/secondary/text, loading), `AppTextField` (label, hint, prefix, validator), `AppSearchBar`, `AppCard`, `StatCard`, `StockStatusBadge`, `ProductTile`, `MovementTile`, `SectionHeader`, `EmptyState`, `ErrorState` (dengan tombol Coba lagi), `LoadingSkeleton` (shimmer), `OfflineBanner`, `ConfirmDialog`, `AppBottomSheet`, `QuantityStepper`, `AppSnackbar` (helper sukses/gagal/info).

### 10.5 Strategi offline-first & sinkronisasi
- **ID** dibuat di perangkat (UUID v4) → sama di SQLite dan Firestore.
- Setiap baris lokal punya `updated_at` (epoch ms), `is_deleted` (0/1), `sync_status` (`synced`/`pending`).
- **Tulis**: transaksi SQLite → tandai `pending` → `SyncService.push()` jika online.
- **Push**: ambil semua baris `pending` → `WriteBatch` Firestore (`set` merge) → tandai `synced`.
- **Pull**: saat login, kembali online, dan tarik-untuk-segarkan → ambil dokumen dengan `updatedAt > lastPulledAt` → *upsert* ke lokal bila versi remote lebih baru dan baris lokal tidak `pending`.
- **Konflik**: *last write wins* berdasarkan `updatedAt` (cukup untuk satu toko satu perangkat utama).
- **Database lokal per akun**: file `sedia_<uid>.db` → data antar akun tidak tercampur.

## 11. Skema data

### 11.1 Cloud Firestore

```
users/{uid}
  ├─ ownerName: string
  ├─ storeName: string
  ├─ email: string
  ├─ createdAt: int           # epoch milidetik
  └─ updatedAt: int

users/{uid}/categories/{categoryId}
  ├─ name: string
  ├─ iconKey: string          # nama ikon, mis. "rice"
  ├─ colorIndex: int          # indeks palet warna kategori (DESIGN.md)
  ├─ isDeleted: bool
  ├─ createdAt / updatedAt: int   # epoch milidetik (mudah dibandingkan saat sync)

users/{uid}/products/{productId}
  ├─ name: string
  ├─ barcode: string?         # unik per akun
  ├─ categoryId: string
  ├─ unit: string             # pcs | kg | liter | karung | dus | pak | renteng | tabung
  ├─ buyPrice: int            # rupiah
  ├─ sellPrice: int
  ├─ stock: double            # mendukung desimal (kg/liter)
  ├─ minStock: double
  ├─ note: string?
  ├─ imageBase64: string?     # thumbnail ≤ 60 KB (P1)
  ├─ isDeleted: bool
  ├─ createdAt / updatedAt: int   # epoch milidetik (mudah dibandingkan saat sync)

users/{uid}/movements/{movementId}
  ├─ productId: string
  ├─ productName: string      # denormalisasi untuk riwayat
  ├─ unit: string             # satuan saat mutasi dicatat
  ├─ type: string             # in | out | adjust | initial
  ├─ reason: string           # restock | customer_return | sold | damaged | expired | own_use | correction | other
  ├─ quantity: double         # selalu positif; arah ditentukan type
  ├─ stockBefore: double
  ├─ stockAfter: double
  ├─ note: string?
  ├─ createdAt / updatedAt: int   # epoch milidetik (mudah dibandingkan saat sync)
```

> Foto disimpan sebagai thumbnail base64 karena Firebase Storage pada proyek baru membutuhkan paket berbayar (Blaze).

**Security rules (`firestore.rules`):**
```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

### 11.2 SQLite (lokal)

| Tabel | Kolom |
|---|---|
| `categories` | `id` TEXT PK, `name` TEXT, `icon_key` TEXT, `color_index` INT, `is_deleted` INT, `created_at` INT, `updated_at` INT, `sync_status` TEXT |
| `products` | `id` TEXT PK, `name` TEXT, `barcode` TEXT, `category_id` TEXT, `unit` TEXT, `buy_price` INT, `sell_price` INT, `stock` REAL, `min_stock` REAL, `note` TEXT, `image_base64` TEXT, `low_stock_notified` INT, `is_deleted` INT, `created_at` INT, `updated_at` INT, `sync_status` TEXT |
| `movements` | `id` TEXT PK, `product_id` TEXT, `product_name` TEXT, `unit` TEXT, `type` TEXT, `reason` TEXT, `quantity` REAL, `stock_before` REAL, `stock_after` REAL, `note` TEXT, `created_at` INT, `updated_at` INT, `sync_status` TEXT |

Indeks: `products(barcode)`, `products(category_id)`, `movements(product_id)`, `movements(created_at)`.

`shared_preferences`: `onboarding_seen`, `last_pulled_at_<uid>`, `daily_reminder_enabled`, `daily_reminder_time`, `theme_mode`.

## 12. Validasi & penanganan error

**Validasi form (terpusat di `core/utils/validators.dart`):**

| Field | Aturan |
|---|---|
| Email | wajib, format email |
| Kata sandi | wajib, ≥ 8 karakter; konfirmasi harus sama |
| Nama barang | wajib, 2–60 karakter |
| Barcode | opsional, angka/huruf 4–32 karakter, **unik** per akun |
| Harga beli / jual | wajib, angka ≥ 0; peringatan (bukan blokir) bila harga jual < harga beli |
| Stok awal / minimum | wajib, angka ≥ 0 |
| Jumlah mutasi | wajib, > 0; keluar ≤ stok tersedia |

**Keadaan layar (setiap layar berbasis data):**

| Keadaan | Tampilan |
|---|---|
| Loading | Skeleton shimmer sesuai bentuk konten (bukan spinner polos) |
| Kosong | Ilustrasi + judul + penjelasan + tombol aksi (mis. "Tambah barang pertama") |
| Gagal | Ikon + pesan ramah + tombol **Coba lagi** |
| Offline | Banner tipis di atas + data lokal tetap tampil |
| Sukses aksi | Snackbar hijau + getar ringan |

Error Firebase (auth, jaringan, izin) dipetakan ke pesan bahasa Indonesia di `core/errors/`. Tidak ada `print` error mentah ke pengguna.

## 13. Paket yang digunakan (rencana)

| Kebutuhan | Paket |
|---|---|
| State, route, DI | `get` |
| Firebase | `firebase_core`, `firebase_auth`, `cloud_firestore` |
| Database lokal | `sqflite`, `path` |
| Preferensi | `shared_preferences` |
| Scan barcode | `mobile_scanner` |
| Notifikasi | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Koneksi | `connectivity_plus` |
| Format | `intl` |
| ID | `uuid` |
| Grafik (P1) | `fl_chart` |
| Ekspor & bagikan (P1) | `csv`, `share_plus`, `path_provider` |
| Foto (P1) | `image_picker`, `flutter_image_compress` |
| Izin | `permission_handler` |
| Ikon & splash | `flutter_launcher_icons`, `flutter_native_splash` (dev) |
| Lint | `flutter_lints` + aturan tambahan di `analysis_options.yaml` |

Versi final dikunci di `pubspec.yaml` saat proyek dibuat. Semua paket dicatat di laporan (syarat atribusi).

## 14. Standar kualitas kode

- **Tanpa logika bisnis di view**; widget > ±150 baris dipecah menjadi widget kecil di folder `widgets/` modul.
- **Reusable dulu**: komponen yang dipakai ≥ 2 kali masuk `app/widgets/`; warna, ukuran, teks tidak di-*hardcode* (pakai `AppColors`, `AppSpacing`, `AppTypography`).
- **Penamaan**: file `snake_case`, kelas `PascalCase`, satu kelas utama per file; akhiran jelas (`*_controller.dart`, `*_view.dart`, `*_binding.dart`, `*_repository.dart`, `*_service.dart`).
- **Model immutable** dengan `copyWith`, `fromMap/toMap` (SQLite) dan `fromFirestore/toFirestore`.
- `const` constructor di mana memungkinkan; `ListView.builder` untuk daftar panjang; controller membersihkan resource di `onClose()`.
- `flutter analyze` tanpa peringatan dan `dart format` sebelum setiap commit.
- Komentar dokumentasi (`///`) pada kelas publik di service & repository.
- Pesan commit konvensional: `feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`.

## 15. Pengujian

**Otomatis (`flutter test`):**
- Unit: `Validators`, `Formatters`, serialisasi model (`toMap`/`fromMap`), `StockService` (hitung stok sesudah, tolak stok negatif, penyesuaian), logika gabung sinkron (remote vs lokal).
- Widget: `LoginView` menampilkan error validasi; `EmptyState` & `ErrorState` merender dan memanggil aksi.

**Skenario uji manual (untuk laporan):**

| No | Skenario | Hasil yang diharapkan |
|---|---|---|
| 1 | Daftar dengan email yang sudah dipakai | Pesan "Email sudah terdaftar" |
| 2 | Login kata sandi salah | Pesan error ramah, form tidak hilang |
| 3 | Tutup & buka aplikasi setelah login | Langsung ke Beranda |
| 4 | Simpan barang dengan field wajib kosong | Pesan validasi di setiap field |
| 5 | Barcode duplikat | Ditolak dengan pesan jelas |
| 6 | Mutasi keluar melebihi stok | Ditolak, stok tidak berubah |
| 7 | Stok turun ≤ minimum | Notifikasi muncul, badge "Menipis" |
| 8 | Scan barcode tidak terdaftar | Tawaran tambah barang baru |
| 9 | Izin kamera ditolak | Penjelasan + tombol buka pengaturan |
| 10 | Mode pesawat: tambah mutasi | Tersimpan lokal, banner offline |
| 11 | Online kembali | Data terkirim ke Firestore (cek konsol) |
| 12 | Daftar barang kosong | Empty state + tombol tambah |
| 13 | Hapus kategori yang dipakai | Ditolak dengan alasan |
| 14 | Ekspor CSV | File terbuat & dapat dibagikan |

## 16. Pembagian tugas

| Anggota | Bagian | Porsi |
|---|---|---|
| **Putra Adiansyah** | Arsitektur & setup proyek, Firebase, database lokal & sinkronisasi, autentikasi, barang, mutasi, scan barcode, notifikasi, dashboard, laporan, build APK | ± 70% |
| **Muhammad Alfathan Ramadhan** | Modul Profil & Pengaturan, Onboarding, halaman Tentang, README | ± 20% |
| **Abdulrouf Fitrah** | Aset (logo, ikon aplikasi, splash), skenario uji & dokumentasi hasil uji, video demo | ± 10% |

Setiap anggota wajib mampu menjelaskan alur dan kode bagiannya saat demo (akan dibuatkan dokumen belajar setelah aplikasi selesai).

## 17. Rencana kerja

| Hari | Tanggal | Target |
|---|---|---|
| H1 | Rab, 16 Des | PRD, referensi & DESIGN.md, setup proyek Flutter + Firebase + struktur folder + tema |
| H2 | Kam, 17 Des | Komponen UI bersama, autentikasi (splash, login, daftar, lupa sandi), database lokal |
| H3 | Jum, 18 Des | Kategori & barang (CRUD lokal + Firestore), daftar/detail/form barang |
| H4 | Sab, 19 Des | Mutasi + riwayat, scan barcode, notifikasi stok menipis |
| H5 | Min, 20 Des | Sinkronisasi offline-first, dashboard, banner offline |
| H6 | Sen, 21 Des | P1: laporan, ekspor CSV, daftar kulakan, onboarding, profil |
| H7 | Sel, 22 Des | Polishing UI, pengujian, perbaikan bug, APK rilis, README |
| H8 | Rab, 23 Des | Laporan PDF, video demo, latihan presentasi |

Urutan prioritas jika waktu mepet: **P0 seluruhnya stabil > P1 > P2.**

## 18. Risiko & mitigasi

| Risiko | Mitigasi |
|---|---|
| Kamera emulator tidak bisa scan | Input barcode manual; demo pakai HP asli |
| Konflik data sinkron | ID dari perangkat, *last write wins*, satu perangkat utama |
| Kuota Firestore gratis | Pull inkremental (`updatedAt > lastPulledAt`), bukan ambil semua |
| Izin notifikasi/kamera ditolak | Penjelasan sebelum minta izin + fallback |
| Waktu sangat terbatas | Kerjakan P0 dulu; P1/P2 opsional |
| Anggota tidak memahami kode saat tanya jawab | Dokumen belajar (cara kerja, alur, penjelasan kode) + sesi latihan sebelum demo |

## 19. Luaran & definisi selesai

| Luaran | Selesai bila |
|---|---|
| **APK rilis** | `app-release.apk` terpasang & alur demo berjalan tanpa crash di HP asli |
| **Repositori Git** | Kode lengkap, README (fitur, screenshot, cara menjalankan, struktur folder), riwayat commit seluruh anggota |
| **Laporan PDF (≤ 10 hal)** | Latar belakang, pengguna sasaran, daftar fitur, rancangan UI, arsitektur, skema data, hasil pengujian, sumber (paket, aset, bantuan AI) |
| **Video demo (3–5 menit)** | Mengikuti alur utama §7 dari login sampai fitur inti |

## 20. Sumber & atribusi

- Struktur acuan: aplikasi praktikum **TokoKita** (Pertemuan 1–9) dan **praktik_firebase** (Pertemuan 11).
- Paket pihak ketiga: lihat §13 (dicatat lengkap dengan lisensi di laporan).
- Bantuan AI: Claude (Anthropic) dipakai untuk penyusunan PRD, rancangan desain, dan bantuan penulisan kode — dicatat di laporan sesuai ketentuan brief.
