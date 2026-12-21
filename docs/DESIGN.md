# DESIGN.md — Sedia

Acuan desain visual dan interaksi aplikasi **Sedia**. Semua nilai di dokumen ini menjadi token di `lib/app/core/theme/` — **tidak ada warna, ukuran, atau radius yang ditulis langsung di widget**.

> **Referensi:** gaya *Inventix Mobile App — SaaS Warehouse Dashboard* (Dribbble, [tautan](https://dribbble.com/shots/25487838-Inventix-Mobile-App-SaaS-Warehouse-Dashboard)), gambar: `referensi design.png`. Yang diadaptasi adalah **bahasa visualnya** (kartu putih lembut, biru royal, tipografi geometris tegas, bar chart berpola arsir, gauge bergaris, navigasi pil). Nama, logo, dan konten tetap milik Sedia. Referensi dicatat di laporan.

---

## 1. Prinsip desain

1. **Tenang dan lapang** — latar abu-abu sangat muda, konten di kartu putih membulat besar, banyak ruang kosong. Satu kartu = satu informasi.
2. **Angka adalah pahlawan** — angka penting (stok, nilai persediaan) besar dan tebal; label kecil dan abu-abu.
3. **Satu warna aksen** — biru royal untuk aksi dan data utama. Warna lain hanya untuk makna (aman/menipis/habis).
4. **Terbaca sekilas oleh pemilik toko** — status stok selalu punya warna + teks, target sentuh ≥ 48 dp, bahasa Indonesia sehari-hari.
5. **Konsisten** — setiap layar memakai komponen yang sama dari `app/widgets/`.

---

## 2. Warna

### 2.1 Palet dasar (`AppColors`)

| Token | Hex | Pemakaian |
|---|---|---|
| `primary` | `#1A56E8` | Tombol utama, bar grafik, nav aktif, tautan, ikon aktif |
| `primaryDark` | `#0F3FB8` | Tekan (pressed) tombol utama |
| `primarySoft` | `#E8EFFE` | Latar ikon/chip bernuansa biru, sorotan |
| `background` | `#F4F5F9` | Latar scaffold |
| `surface` | `#FFFFFF` | Kartu, nav bar, bottom sheet, field |
| `surfaceMuted` | `#F7F8FA` | Wadah kartu bertingkat, latar thumbnail |
| `border` | `#ECEEF3` | Garis pemisah, outline field idle |
| `textPrimary` | `#12141A` | Judul, angka, nama barang |
| `textSecondary` | `#6B7280` | Label, keterangan |
| `textTertiary` | `#9CA3AF` | Placeholder, header kolom, label sumbu |
| `ink` | `#12141A` | Tooltip grafik & snackbar (latar gelap) |

### 2.2 Warna makna (status)

| Token | Hex | Soft (latar) | Makna |
|---|---|---|---|
| `success` | `#12B76A` | `#E7F8F0` | Stok **Aman**, mutasi berhasil |
| `warning` | `#F79009` | `#FEF3E2` | Stok **Menipis** |
| `danger` | `#F04438` | `#FEECEB` | Stok **Habis**, hapus, error |
| `trendUp` | = `primary` | — | Panah naik (barang masuk) |
| `trendDown` | = `danger` | — | Panah turun (barang keluar) |

### 2.3 Gradien gauge (dari referensi)

| Gauge | Warna awal → akhir | Dipakai saat |
|---|---|---|
| `gaugeWarm` | `#FDB022` → `#F04438` | Persentase tinggi / perhatian |
| `gaugeCool` | `#7DA3F7` → `#1A56E8` | Persentase rendah / netral |

Bagian gauge yang belum terisi: `#E4E7EC`.

### 2.4 Warna kategori (ikon kategori)

Delapan pasangan (ikon, latar soft) agar daftar barang tidak monoton: biru `#1A56E8/#E8EFFE`, oranye `#F79009/#FEF3E2`, hijau `#12B76A/#E7F8F0`, ungu `#7A5AF8/#F0EDFF`, merah muda `#EE46BC/#FDEAF7`, toska `#0BA5EC/#E6F6FE`, kuning `#CA8504/#FEF7C3`, abu `#667085/#F2F4F7`.

---

## 3. Tipografi

**Font: Plus Jakarta Sans** — font geometris karya studio Indonesia (Tokotype), mirip karakter tipografi referensi. Lisensi SIL OFL. **Dibundel di `assets/fonts/`** (Regular 400, Medium 500, SemiBold 600, Bold 700, ExtraBold 800) agar tetap tampil benar saat offline.

| Token (`AppTypography`) | Ukuran / Tebal / Tinggi baris | Contoh pemakaian |
|---|---|---|
| `display` | 30 / 800 / 1.1, letter-spacing −0.5 | Angka hero: nilai persediaan |
| `headline` | 24 / 700 / 1.2, −0.3 | Judul halaman: "Beranda", "Barang" |
| `statValue` | 26 / 700 / 1.1, −0.3 | Angka di kartu statistik |
| `title` | 17 / 700 / 1.3 | Judul kartu: "Perlu dikulak" |
| `subtitle` | 15 / 600 / 1.4 | Judul item, nama barang di detail |
| `body` | 14 / 500 / 1.45 | Teks umum, nama barang di list |
| `bodyStrong` | 14 / 700 / 1.45 | Nilai di kolom kanan tabel |
| `label` | 13 / 600 / 1.3 | Label field, tombol kecil |
| `caption` | 12 / 500 / 1.3 | Header kolom, keterangan kartu statistik |
| `micro` | 11 / 600 / 1.2 | Badge, label sumbu, legenda |
| `button` | 15 / 700 / 1.0 | Teks tombol |

Aturan: angka memakai `FontFeature.tabularFigures()` agar sejajar di tabel. Maksimal 3 ukuran teks per kartu.

---

## 4. Spasi, radius, bayangan

**Spasi (`AppSpacing`, kelipatan 4):** `xxs 4 · xs 8 · sm 12 · md 16 · lg 20 · xl 24 · xxl 32 · xxxl 48`

- Padding horizontal layar: **16** (`md`).
- Jarak antarkartu: **12** (`sm`).
- Padding dalam kartu: **16** (kecil) / **20** (besar).
- Tinggi baris list barang: **56**.

**Radius (`AppRadius`):** `sm 10` (thumbnail, badge) · `md 14` (field, tombol) · `lg 20` (kartu dalam) · `xl 24` (kartu utama) · `xxl 28` (bottom sheet, nav bar) · `full 999` (pil, tombol bulat).

**Bayangan (`AppShadows`)** — sangat halus, seperti referensi:
- `card`: `0 4 24 rgba(16,24,40,0.04)` + `0 1 2 rgba(16,24,40,0.03)`
- `floating` (nav bar, tombol bulat panah): `0 8 28 rgba(16,24,40,0.10)`
- Tidak ada bayangan tebal atau border gelap.

---

## 5. Ikon

- Gaya **outline**, ketebalan garis seragam, ukuran **20** (dalam tombol/list) atau **22** (nav). Paket: `lucide_icons_flutter` (fallback: Material *rounded outlined*).
- Ikon dalam kotak/lingkaran berlatar *soft* warna yang sama (mis. ikon biru di atas `primarySoft`).
- Semua ikon tanpa label diberi `tooltip`/`semanticLabel`.

---

## 6. Komponen

Setiap komponen di bawah adalah widget di `lib/app/widgets/` dan dipakai ulang di seluruh aplikasi.

### 6.1 `AppCard`
Latar `surface`, radius `xl 24`, bayangan `card`, padding 16–20. Varian `AppCard.muted` (latar `surfaceMuted`, tanpa bayangan) untuk wadah kartu bertingkat (seperti "Warehouse Storage" di referensi).

### 6.2 `SectionCard` (kartu berjudul)
```
┌──────────────────────────────────────┐
│ Perlu dikulak                    (→) │  ← title 17/700 + CircleIconButton
│ Barang               Stok    Minimum │  ← header kolom caption 12 abu
│ [ikon] Beras 5 kg     3 krg    5 krg │  ← baris 56 dp
│ [ikon] Minyak 2 L     0        6     │
└──────────────────────────────────────┘
```
Tombol panah: lingkaran 36, latar `surfaceMuted`, ikon panah kanan 18.

### 6.3 `StatCard`
Label `caption` abu → angka `statValue` → `TrendChip` (panah + persen, biru naik / merah turun) di samping angka. Dua kartu sejajar (grid 2 kolom, jarak 12). Varian `highlighted`: latar `primary`, teks putih.

### 6.4 `AppBarChart` (grafik batang berkelompok — custom painter)
- Dua seri per kelompok: **Masuk** = batang `primary` solid, **Keluar** = batang **berpola arsir diagonal** abu (`#C9CED8` garis di atas `#F2F4F7`), persis gaya referensi.
- Lebar batang 14, jarak dalam kelompok 4, sudut atas-bawah radius 4.
- Garis sumbu Y tanpa garis grid tebal; label sumbu `micro` abu.
- Ketuk batang → **tooltip gelap** (`ink`, radius 8) berisi angka tebal putih + keterangan kecil.
- Legenda di bawah: titik bulat 8 + label `caption`.
- Animasi tumbuh dari bawah 600 ms `easeOutCubic`.
- Tombol periode: pil `primary` "7 hari ▾" (teks putih `label`).

### 6.5 `SegmentedGauge` (gauge bergaris — custom painter)
Deretan ±36 batang vertikal tipis (lebar 4, jarak 2, tinggi 28) dengan gradien `gaugeWarm`/`gaugeCool` pada bagian terisi dan `#E4E7EC` sisanya. Persentase besar (`title`) di kanan. Label kecil di bawah: "Habis · Minimum · Aman". Dipakai di kartu **"Kesehatan stok per kategori"** dan detail barang (posisi stok terhadap batas minimum).

### 6.6 `ProductTile`
Thumbnail 40×40 radius `sm` (foto barang, atau ikon kategori di atas latar soft kategori) · nama `body` 600 + sub-teks `caption` (kategori · barcode) · kanan: jumlah stok `bodyStrong` + satuan `caption` + `StockStatusBadge`.

### 6.7 `StockStatusBadge`
Pil kecil radius `full`, padding 4×8, teks `micro`: **Aman** (hijau), **Menipis** (oranye), **Habis** (merah) — latar soft, teks warna penuh.

### 6.8 `MovementTile`
Ikon panah dalam lingkaran 40 (masuk: `primarySoft` + panah bawah-kiri biru; keluar: `#FEECEB` + panah atas-kanan merah; penyesuaian: abu + ikon timbangan) · nama barang + alasan & jam · kanan: `+12` biru / `−4` merah (`bodyStrong`) + "stok 8 → 12" `caption`.

### 6.9 `AppBottomNav` (navigasi pil melayang)
Bar putih melayang (margin 16 kiri-kanan-bawah), radius `xxl 28`, tinggi 64, bayangan `floating`. Item tidak aktif: ikon abu 22. **Item aktif melebar menjadi pil `primary` berisi ikon putih + label putih** (`label` 13/700), animasi lebar 250 ms. Item: **Beranda · Barang · Scan · Riwayat · Profil** (Scan membuka halaman pemindai).

### 6.10 `AppTopBar`
Kiri: logo Sedia (ikon + wordmark `subtitle` 18/800) pada Beranda; judul halaman `headline` pada tab lain. Kanan: tombol ikon polos (cari, lonceng dengan titik merah jika ada stok menipis). Di bawahnya judul halaman besar + aksi sekunder (mis. ikon kalender) seperti referensi.

### 6.11 `AppButton`
| Varian | Tampilan |
|---|---|
| `primary` | Latar `primary`, teks putih `button`, tinggi 54, radius `md 14`, lebar penuh |
| `secondary` | Latar `surface`, border `border`, teks `textPrimary` |
| `tonal` | Latar `primarySoft`, teks `primary` |
| `danger` | Latar `danger`, teks putih |
| `text` | Tanpa latar, teks `primary` |
Status loading: teks diganti spinner putih 20; tombol tidak bisa ditekan dua kali. Efek tekan: skala 0.98.

### 6.12 `AppTextField`
Label di atas (`label` 13/600, jarak 8). Field tinggi 54, latar `surface`, border 1 `border`, radius `md 14`, padding horizontal 16. Fokus: border 1.5 `primary`. Error: border `danger` + teks error `caption` merah di bawah dengan ikon. Ikon prefix abu 20. Varian `AppSearchField`: radius `full`, ikon cari, tombol hapus.

### 6.13 `AppChip` (filter)
Tinggi 36, radius `full`. Tidak aktif: latar `surface`, border `border`, teks `textSecondary`. Aktif: latar `primary`, teks putih. Daftar chip bisa di-scroll horizontal.

### 6.14 `QuantityStepper`
Tombol − dan + bulat 44 (`surfaceMuted`) mengapit angka besar `statValue` yang bisa diketik. Dipakai di form mutasi.

### 6.15 Umpan balik
- **Snackbar** (`AppSnackbar`): melayang di atas nav, latar `ink`, radius `md`, ikon status berwarna di kiri, teks putih `body`, 3 detik.
- **Dialog konfirmasi**: radius `xl`, ikon dalam lingkaran soft di atas, judul `title`, isi `body`, dua tombol (secondary + primary/danger) sejajar.
- **Bottom sheet**: radius atas `xxl`, handle 40×4 abu di atas, padding 20.
- **Haptic**: `HapticFeedback.lightImpact()` saat simpan sukses dan scan berhasil.

---

## 7. Keadaan layar

| Keadaan | Desain |
|---|---|
| **Loading** | Skeleton shimmer berbentuk sama dengan konten (kartu, baris list) — warna `#EEF0F4` → `#F7F8FA`, 1200 ms |
| **Kosong** | Lingkaran 88 `primarySoft` berisi ikon 36 biru → judul `title` → keterangan `body` abu (maks. 2 baris, rata tengah) → tombol `primary`/`tonal` |
| **Gagal** | Sama seperti kosong dengan lingkaran `#FEECEB` + ikon merah, tombol **Coba lagi** |
| **Offline** | Banner tipis 36 di bawah top bar, latar `#FEF3E2`, ikon awan-coret oranye, teks "Mode offline — perubahan disimpan & disinkronkan nanti" |
| **Tarik untuk segarkan** | `RefreshIndicator` warna `primary` |

---

## 8. Gerak (motion)

| Elemen | Gerak |
|---|---|
| Pindah halaman | `Transition.cupertino` (geser), 300 ms |
| Pindah tab | Fade 200 ms (konten tab dipertahankan dengan `IndexedStack`) |
| Daftar muncul | Fade + geser 12 px dari bawah, bertahap 40 ms per item (maks. 8 item pertama) |
| Angka statistik | Hitung naik (count-up) 700 ms saat Beranda tampil |
| Grafik & gauge | Tumbuh dari 0, 600 ms `easeOutCubic` |
| Tekan kartu/tombol | Skala 0.98, 100 ms |

Gerak tidak boleh menghambat: tidak ada animasi > 700 ms.

---

## 9. Tata letak per layar

### Splash
Latar `primary`, logo Sedia putih di tengah, tagline `caption` putih 70% di bawah. Native splash (`flutter_native_splash`) berwarna sama agar mulus.

### Onboarding (3 slide)
Ilustrasi ikon besar dalam lingkaran bertingkat (`primarySoft`) di 55% atas → judul `headline` → deskripsi `body` abu → indikator titik (aktif = pil biru 24×8) → tombol "Lanjut"/"Mulai sekarang" + "Lewati".

### Masuk / Daftar / Lupa kata sandi
Logo kecil di atas → judul `headline` ("Selamat datang kembali") → subjudul abu → field → tautan "Lupa kata sandi?" kanan → tombol primary → teks "Belum punya akun? **Daftar**" di bawah.

### Beranda (Dashboard) — mengikuti referensi
1. Top bar: logo Sedia · ikon cari · lonceng (titik merah bila ada stok menipis).
2. Sapaan `caption` ("Selamat pagi, Siti") + nama toko `headline` + tombol kalender/laporan.
3. **Dua `StatCard`**: "Nilai persediaan" (Rp, tren vs 7 hari lalu) · "Barang keluar hari ini" (jumlah + tren).
4. **Kartu "Arus stok"** — `AppBarChart` masuk vs keluar 7 hari + pil periode "7 hari ▾".
5. **Kartu "Perlu dikulak"** — tabel barang menipis/habis (Barang · Stok · Minimum) + panah → Daftar Kulakan.
6. **Kartu "Paling laku"** — 5 barang paling banyak keluar (Barang · Keluar).
7. **Kartu "Kesehatan stok per kategori"** — `AppCard.muted` berisi kartu-kartu kategori dengan `SegmentedGauge` (% barang aman).
8. Ruang bawah 96 untuk nav melayang.

### Barang (daftar)
Judul "Barang" + jumlah · `AppSearchField` · baris chip kategori · baris chip status + tombol urutkan · list `ProductTile` dalam `AppCard` · FAB bulat `primary` "+" (di atas nav) untuk tambah barang.

### Detail barang
Header: thumbnail besar 72 + nama `headline` + kategori + badge status. Kartu stok: angka stok `display` + satuan + `SegmentedGauge` posisi stok vs minimum. Grid info 2 kolom (harga beli, harga jual, margin, nilai stok). Dua tombol besar sejajar: **− Keluar** (secondary) · **+ Masuk** (primary). Kartu "Riwayat mutasi" (10 terakhir). Menu ⋮: ubah, sesuaikan stok, hapus.

### Form barang
Kartu foto (ketuk untuk kamera/galeri) → field nama → field barcode dengan tombol scan di kanan → dropdown kategori (bottom sheet pilihan dengan ikon) → chip satuan → dua kolom harga beli/jual (prefix "Rp", format ribuan otomatis) → dua kolom stok awal/minimum → catatan → tombol "Simpan barang" menempel di bawah.

### Scan
Kamera layar penuh, gelap di luar bingkai pemindai 260×260 radius 24 dengan sudut putih tebal dan garis pindai biru beranimasi naik-turun. Atas: tombol tutup, senter. Bawah: "Arahkan kamera ke barcode" + tombol "Ketik manual". Hasil → bottom sheet barang dengan tombol **− Keluar · + Masuk · Detail**.

### Form mutasi
Segmented control 3 opsi (Masuk / Keluar / Penyesuaian) warna sesuai jenis → kartu barang terpilih (ketuk untuk ganti / scan) → `QuantityStepper` besar → pratinjau "Stok: 8 → 12" → chip alasan → catatan → tombol simpan.

### Riwayat
Judul + tombol filter (bottom sheet: jenis, rentang tanggal) · chip jenis cepat · list `MovementTile` dikelompokkan dengan header tanggal sticky ("Hari ini", "Kemarin", "12 Des 2026").

### Laporan
Pil periode (7 / 30 hari) · 2×2 `StatCard` (nilai persediaan, potensi laba, total masuk, total keluar) · `AppBarChart` · kartu "Paling laku" · tombol "Ekspor CSV".

### Daftar Kulakan
List barang menipis dengan checkbox bulat, nama, stok sekarang, dan `QuantityStepper` kecil saran jumlah beli · ringkasan bawah menempel: "8 barang dipilih" + tombol **Kirim ke WhatsApp**.

### Profil
Kartu profil (avatar inisial dalam lingkaran `primary`, nama pemilik, nama toko, email) · kartu status sinkron (terakhir sinkron, jumlah pending, tombol "Sinkronkan sekarang") · grup menu dalam `AppCard` (Kategori, Daftar Kulakan, Laporan, Pengingat & notifikasi, Tentang aplikasi) · tombol "Keluar" merah teks.

---

## 10. Aksesibilitas & bahasa

- Kontras teks utama ≥ 7:1, teks sekunder ≥ 4.5:1 di atas `surface`.
- Status tidak hanya dengan warna — selalu ada teks/ikon.
- Mendukung `textScaleFactor` hingga 1.3 tanpa terpotong (pakai `Flexible`/`FittedBox` untuk angka besar).
- Gaya bahasa: kalimat pendek, kata kerja di depan ("Simpan barang", "Tambah stok"), tanpa "Silakan", tanpa tanda seru di pesan sistem. Pesan error: apa yang terjadi + apa yang harus dilakukan ("Stok tidak cukup. Kurangi jumlah keluar.").
- Format: `Rp 12.500`, `16 Des 2026`, `14.30`, angka desimal pakai koma (`2,5 kg`).

---

## 11. Pemetaan ke kode

| Dokumen | File |
|---|---|
| §2 Warna | `lib/app/core/theme/app_colors.dart` |
| §3 Tipografi | `lib/app/core/theme/app_typography.dart` |
| §4 Spasi/radius/bayangan | `lib/app/core/theme/app_spacing.dart` |
| ThemeData lengkap | `lib/app/core/theme/app_theme.dart` |
| §6–7 Komponen & keadaan | `lib/app/widgets/*.dart` |
| §9 Layar | `lib/app/modules/<fitur>/views/*.dart` |
