# 🍼 Blueprint Aplikasi Pemantauan Tumbuh Kembang Anak (0–5 Tahun)

**Tugas 2 — Pemrograman Mobile**
Dokumen rancangan produk hasil **Diskusi Kelompok BIK**, disusun sebagai dasar pengembangan lebih lanjut.

| Keterangan | Isi |
|---|---|
| Nama | Ahmad Faishal Baihaqi |
| NIM | 20240801192 |
| Program Studi | Teknik Informatika |
| Jenis tugas | Perancangan produk (blueprint), tanpa kode |
| Dokumen asli | [`docs/blueprint-tumbuh-kembang-anak.pdf`](docs/blueprint-tumbuh-kembang-anak.pdf) |

> Dokumen ini merupakan rancangan awal dan terbuka untuk direvisi.

---

## 1. Ringkasan Konsep

Aplikasi berfokus pada pemantauan milestone tumbuh kembang anak usia 0–5 tahun. Alih-alih sekadar mencatat data, aplikasi menempatkan **ibu sebagai pengguna utama** yang dibantu memahami tahap perkembangan anaknya, diingatkan untuk melakukan stimulasi yang sesuai usia, dan didorong mendokumentasikan perkembangan tersebut secara konsisten.

Catatan yang terkumpul berfungsi ganda: sebagai **jejak pertumbuhan** bagi ibu sendiri, dan sebagai **bahan rujukan siap bawa** saat konsultasi ke dokter anak atau petugas Posyandu.

## 2. Target Pengguna

**Pengguna utama** — ibu dengan bayi atau anak usia 0–5 tahun, baik ibu baru yang masih mempelajari tahapan perkembangan anak maupun ibu berpengalaman yang ingin mencatat perkembangan lebih dari satu anak.

**Konteks pemakaian** — mandiri sehari-hari di rumah, dan sesekali dibuka bersama tenaga kesehatan (dokter anak, kader/petugas Posyandu) saat kunjungan atau konsultasi.

## 3. Fitur Utama

### Milestone Tumbuh Kembang
Informasi dan pemantauan tahapan perkembangan anak sesuai usia.
- Dikelompokkan per aspek: **motorik kasar, motorik halus, bahasa, sosial-emosional**
- Disesuaikan otomatis dengan usia anak dari tanggal lahir yang diinput
- Mengacu standar yang diakui (KPSP Kemenkes atau acuan WHO) — perlu validasi tenaga kesehatan sebelum jadi konten final
- Penanda jika suatu milestone belum tercapai pada rentang usia yang disarankan — pengingat halus, **bukan diagnosis**

### To-do List Perkembangan
Daftar aktivitas untuk mendukung tumbuh kembang anak.
- Rekomendasi stimulasi harian/mingguan sesuai usia
- Checklist yang bisa ditandai selesai, dengan riwayat penyelesaian
- Ruang pengingat imunisasi dan jadwal kunjungan Posyandu

### Pencatatan Tumbuh Kembang
Pencatatan perkembangan anak secara berkala.
- Data fisik: **berat badan, tinggi/panjang badan, lingkar kepala**
- Catatan kualitatif harian/mingguan, dengan opsi lampiran foto/video sebagai dokumentasi momen milestone
- Grafik pertumbuhan sederhana untuk melihat tren dari waktu ke waktu

## 4. Tujuan Aplikasi

Membantu ibu memantau dan mendokumentasikan tumbuh kembang anak secara teratur, sehingga catatan tersebut dapat dipakai sebagai bahan referensi saat konsultasi dengan dokter atau petugas Posyandu.

Manfaat turunan:
- **Deteksi dini** — pencatatan konsisten memudahkan ibu maupun tenaga kesehatan mengenali potensi keterlambatan lebih awal
- **Data terstruktur untuk Posyandu** — bila diperluas, catatan aplikasi berpotensi melengkapi pencatatan manual kader

## 5. Alur Pengguna

Alur inti dari sudut pandang ibu: input data anak → dashboard milestone sesuai usia → pengingat to-do stimulasi → pencatatan berkala → ringkasan laporan → dibawa ke sesi konsultasi berikutnya, lalu kembali memantau dashboard untuk periode selanjutnya (alur ulang).

## 6. Struktur Fitur (Peta Aplikasi)

- **Beranda / Dashboard** — ringkasan usia anak & milestone terkini, pengingat to-do minggu ini
- **Profil Anak** — data dasar (multi-anak bila lebih dari satu), riwayat kesehatan singkat
- **Milestone** — daftar per aspek perkembangan, per rentang usia
- **To-do & Stimulasi** — checklist aktivitas, pengingat imunisasi/Posyandu
- **Catatan & Riwayat** — log berkala, grafik pertumbuhan, galeri dokumentasi
- **Laporan** — ringkasan siap cetak/kirim untuk dokter atau kader Posyandu

## 7. Kebutuhan Data

| Kelompok data | Contoh isi |
|---|---|
| Data anak | Nama, tanggal lahir, jenis kelamin, urutan anak (bila multi-anak) |
| Data acuan milestone | Daftar milestone per rentang usia dan aspek perkembangan (sumber: Kemenkes/WHO) |
| Data catatan berkala | Tanggal, berat/tinggi/lingkar kepala, catatan teks, lampiran foto |
| Data to-do | Daftar aktivitas per usia, status selesai/belum |
| Riwayat kunjungan | Tanggal kunjungan dokter/Posyandu, catatan hasil kunjungan (opsional) |

## 8. Usulan Tahapan Pengembangan

| Tahap | Isi |
|---|---|
| **Tahap 1 — MVP** | Profil anak, milestone sesuai usia, to-do list dasar, pencatatan perkembangan manual |
| **Tahap 2 — Penguatan konsultasi** | Notifikasi/pengingat, grafik pertumbuhan otomatis, ekspor laporan (PDF) untuk dibawa saat konsultasi |
| **Tahap 3 — Perluasan daring** | Integrasi dengan tenaga kesehatan/kader Posyandu, komunitas sesama ibu, opsi konsultasi |

## 9. Hal yang Perlu Didiskusikan Lanjut

- **Standar acuan milestone** — KPSP Kemenkes, standar WHO, panduan IDAI, atau kombinasi; perlu validasi bersama tenaga kesehatan
- **Platform** — Android, iOS, atau web lebih dulu, mengingat target pengguna dan kebiasaan akses
- **Nama & identitas aplikasi** — belum ditentukan dalam diskusi
- **Model keberlanjutan** — gratis, freemium, atau kerja sama dengan institusi (Posyandu/Puskesmas)

---

## 📁 Isi Repositori

```text
.
├── README.md                                  # Ringkasan blueprint (dokumen ini)
└── docs/
    └── blueprint-tumbuh-kembang-anak.pdf      # Dokumen blueprint asli
```

Disusun berdasarkan hasil Diskusi Kelompok BIK — Pemrograman Mobile.
