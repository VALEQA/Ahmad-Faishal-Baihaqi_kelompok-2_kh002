# 📱 Pemrograman Mobile — Ahmad Faishal Baihaqi

Kumpulan tugas mata kuliah **Pemrograman Mobile** dalam satu repositori.
Tiap tugas punya folder sendiri dengan riwayat commit aslinya, jadi tetap bisa
dibuka dan dijalankan satu per satu.

| Keterangan | Isi |
|---|---|
| Nama | Ahmad Faishal Baihaqi |
| NIM | 20240801192 |
| Program Studi | Teknik Informatika |
| Kelas | KH002 — Kelompok 2 |

---

## 📚 Daftar Tugas

| Tugas | Judul | Materi | Teknologi | Folder |
|---|---|---|---|---|
| **2** | Blueprint Aplikasi Pemantauan Tumbuh Kembang Anak 0–5 Tahun | Perancangan produk (diskusi kelompok BIK) | Dokumen (PDF + Markdown) | [`tugas-2-blueprint/`](tugas-2-blueprint/) |
| **3** | Profil Interaktif Berbasis NIM | Layout dasar: Container, Row, Column, FlutterLogo, BoxDecoration | Flutter · Dart | [`tugas-3-layout-flutter/`](tugas-3-layout-flutter/) |
| **4** | Personal Profile Card | Thematic design, reusable component, Intent (`url_launcher`) | Flutter · Dart | [`tugas-4-profile-card/`](tugas-4-profile-card/) |
| **5** | Aplikasi Pencatatan Stok Barang | Form validation berlapis + penyimpanan Cloud Firestore | Flutter · Firebase | [`tugas-5-stok-barang/`](tugas-5-stok-barang/) |
| **8** | Localization & API Service | Internasionalisasi (`l10n`), model, dan service layer | Flutter · Dart | [`tugas-8-localization/`](tugas-8-localization/) |

---

## 🚀 Cara Menjalankan

Tugas 2 berupa dokumen — cukup buka folder `tugas-2-blueprint/` (README + PDF).

Tugas 3, 4, 5, dan 8 berupa aplikasi Flutter. Dari root repo:

```bash
cd tugas-3-layout-flutter     # atau tugas-4-profile-card, dst.
flutter pub get
flutter run
```

Catatan:
- Tugas 5 butuh konfigurasi Firebase (`android/app/google-services.json` sudah disertakan).
- Tugas 8 butuh koneksi internet untuk memanggil API.

---

## 🧰 Lingkungan Pengembangan

- **Flutter SDK** 3.x + **Dart 3**
- Material Design (Material 3 pada tugas terbaru)
- **Firebase** (Firestore) untuk tugas 5
- Target platform: Android, iOS, Web, Windows, macOS, Linux

---

## 📁 Struktur Repositori

```text
.
├── README.md                     # Halaman index ini
├── tugas-2-blueprint/            # Dokumen rancangan produk
├── tugas-3-layout-flutter/       # Praktikum layout Flutter
├── tugas-4-profile-card/         # Tema + reusable component + url_launcher
├── tugas-5-stok-barang/          # Form validation + Firestore
└── tugas-8-localization/         # l10n + API service
```

Proyek tugas akademik — bebas dipakai sebagai referensi belajar.
