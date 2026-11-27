# Personal Profile Card — Flutter

Tugas harian praktikum **Pemrograman Mobile**  
Materi: *Thematic Design, Reusable Component, Intent (`url_launcher`)*

| Keterangan | Isi |
|---|---|
| Nama | Ahmad Faishal Baihaqi |
| NIM | 20240801192 |
| Program Studi | Teknik Informatika |
| Dosen Pengampu | Bayu Sulistiyanto Ipung Sutejo, S.Kom., M.Kom |

## Perhitungan ukuran (d = digit terakhir NIM = 2)

| Properti | Rumus | Hasil |
|---|---|---|
| Padding card | 16 + d | 18 px |
| Rounded card | 8 + d | 10 px |
| Tinggi tombol | 40 + d | 42 px |
| Rounded tombol | 4 + d | 6 px |
| Ukuran avatar | 40 + (2 × d) | 44 px |
| Jarak nama dan NIM | 8 + d | 10 px |

## Struktur file

```
lib/
├── main.dart                 # Card profil + perakitan halaman
├── theme/
│   └── app_theme.dart        # ThemeData: warna & background (tanpa tipografi)
└── widgets/
    └── app_button.dart       # AppButton reusable + Intent url_launcher
```

Pemisahan ini membuat tiap file punya satu tanggung jawab: tema hanya mengatur
warna, `AppButton` hanya mendefinisikan komponen tombol yang bisa dipakai ulang,
dan `main.dart` menyusun tampilan profil serta memanggil komponen tersebut.

## Detail implementasi

- **Theme** — `ThemeData(primarySwatch: Colors.blue, scaffoldBackgroundColor:
  Colors.white, useMaterial3: true)` pada `AppTheme.lightTheme`, dipasang lewat
  `MaterialApp.theme`. Tipografi tidak diatur di file tema.
- **Reusable component** — `AppButton` menerima `label` (wajib), `icon`, `url`,
  `height`, dan `borderRadius`, sehingga tombol bisa dipanggil berulang tanpa
  menulis ulang kode.
- **Intent** — tombol membuka profil GitHub lewat
  `launchUrl(uri, mode: LaunchMode.externalApplication)` dari paket `url_launcher`.
- **Card profil** — `CircleAvatar` radius `avatarSize / 2 = 22`, dan seluruh `Text`
  tidak diberi properti `style`.

## Menjalankan

```bash
flutter pub get
flutter run
```

Butuh Android SDK / emulator atau device fisik. Tombol **Kunjungi GitHub Saya**
akan membuka `https://github.com/VALEQA` di browser eksternal.
