# LAPORAN PRAKTIKUM PEMROGRAMAN APLIKASI MOBILE
## MODUL 8: IMPLEMENTASI MODEL USER DAN MODEL ADMIN DENGAN OPERASI CRUD BERBASIS IDENTITAS MAHASISWA

---

### IDENTITAS MAHASISWA
* **Nama Mahasiswa** : [Nama Mahasiswa]
* **Nomor Induk Mahasiswa (NIM)** : 20240801192
* **Program Studi** : [Teknik Informatika / Sistem Informasi]
* **Mata Kuliah** : Pemrograman Aplikasi Mobile
* **Dosen Pengampu** : [Nama Dosen Pengampu]
* **Tanggal Pelaksanaan** : 20 November 2026

---

## 1. PENDAHULUAN DAN TUJUAN PRAKTIKUM

### 1.1 Latar Belakang
Pada pengembangan perangkat lunak berbasis Flutter, pengelolaan data terstruktur memerlukan pemisahan tanggung jawab (*separation of concerns*) antara representasi data (Model), logika komunikasi data (Service), serta antarmuka visual (View/UI). Pada modul sebelumnya, telah diimplementasikan entitas `User` beserta `ApiService` yang mendukung operasi dasar CRUD (*Create, Read, Update, Delete*). Pada praktikum ini, sistem dikembangkan lebih lanjut dengan menambahkan entitas baru bernama `Admin` yang memiliki skema atribut dan pola operasional berbeda, serta mengintegrasikan parameter penomoran identitas unik berbasis Nomor Induk Mahasiswa (NIM).

### 1.2 Tujuan Praktikum
1. Menerapkan pemisahan file model dan service antara entitas `User` dan `Admin`.
2. Mengimplementasikan serialisasi dan deserialisasi data objek menggunakan metode `factory .fromJson()`.
3. Menghitung dan menerapkan variabel angka unik berbasis tiga digit terakhir NIM untuk penentuan ID User dan ID Admin.
4. Mempertahankan dan menguji operasi CRUD pada entitas `User` (GET, POST, PUT, PATCH, DELETE).
5. Mengimplementasikan operasi selektif pada entitas `Admin` meliputi `getAdmins()`, `getAdmin(id)`, dan `deleteAdmin(id)`.
6. Membangun antarmuka pengguna interaktif di Flutter untuk menampilkan daftar, detail informasi, serta pengujian transaksi data.

---

## 2. KETENTUAN ANGKA BERDASARKAN NIM

Berdasarkan petunjuk pengerjaan praktikum, variabel angka dihitung dari tiga digit terakhir NIM mahasiswa dengan ketentuan pergeseran digit tengah ke posisi paling belakang.

### 2.1 Perhitungan Variabel N
* **NIM Mahasiswa:** `20240801192`
* **Tiga Digit Terakhir:** `192`
* **Digit Pertama:** `1`
* **Digit Kedua (Tengah):** `9`
* **Digit Ketiga (Terakhir):** `2`
* **Aturan Pergeseran:** Angka tengah (`9`) digeser ke posisi paling belakang, menghasilkan urutan digit: `1`, `2`, `9`.
* **Nilai N:** `129`

### 2.2 Penentuan Identitas Objek (ID)
1. **ID User:**
   $$\text{ID User} = 1499 + N = 1499 + 129 = 1628$$
2. **ID Admin:**
   $$\text{ID Admin} = 792 + N = 792 + 129 = 921$$

### 2.3 Implementasi pada Kode Program (`lib/config/nim_config.dart`)
Konfigurasi perhitungan ini diisolasi ke dalam sebuah kelas statis agar dapat diakses secara konsisten oleh seluruh lapisan aplikasi:

```dart
class NimConfig {
  static const String nim = '20240801192';

  static String get tigaDigitTerakhir => nim.substring(nim.length - 3);

  static int get n {
    final t = tigaDigitTerakhir;
    return int.parse('${t[0]}${t[2]}${t[1]}');
  }

  static int get idUser => 1499 + n;

  static int get idAdmin => 792 + n;
}
```

---

## 3. STRUKTUR ARSITEKTUR FILE DAN DIREKTORI

Proyek disusun dengan memisahkan berkas model, service, konfigurasi, dan tampilan antarmuka secara modular:

```text
pert8/
├── lib/
│   ├── config/
│   │   └── nim_config.dart         # Perhitungan nilai N, ID User, dan ID Admin
│   ├── l10n/
│   │   ├── app_localizations.dart  # Konfigurasi lokalisasi bahasa
│   │   ├── app_localizations_en.dart
│   │   └── app_localizations_id.dart
│   ├── models/
│   │   ├── user_model.dart         # Model representasi data User
│   │   └── admin.dart              # Model representasi data Admin
│   ├── services/
│   │   ├── api_service.dart        # Logika komunikasi data CRUD User
│   │   └── admin_service.dart      # Logika komunikasi data Admin
│   └── main.dart                   # Antarmuka utama, navigasi tab, dan tester API
├── pubspec.yaml                    # Manajemen dependensi aplikasi
└── analysis_options.yaml           # Konfigurasi linter Dart
```

---

## 4. IMPLEMENTASI MODEL DATA

### 4.1 Model User (`lib/models/user_model.dart`)
Model `User` merepresentasikan entitas pengguna dengan empat properti wajib: `id`, `name`, `email`, dan `city`. Deserialisasi data dari Map JSON ditangani oleh konstruktor factory `User.fromJson()`.

```dart
class User {
  final int id;
  final String name;
  final String email;
  final String city;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String parsedCity = '';
    if (json['address'] != null && json['address'] is Map) {
      parsedCity = json['address']['city']?.toString() ?? '';
    } else if (json['city'] != null) {
      parsedCity = json['city'].toString();
    }

    return User(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      city: parsedCity,
      email: json['email']?.toString() ?? '',
    );
  }
}
```
*Catatan Implementasi:* Parser properti `city` dirancang adaptif terhadap dua format: format objek bersarang (`address.city`) standar API eksternal dan format field langsung (`city`).

### 4.2 Model Admin (`lib/models/admin.dart`)
Model `Admin` dibuat pada berkas terpisah sesuai ketentuan tugas dengan atribut: `id`, `name`, `email`, dan `department`.

```dart
class Admin {
  final int id;
  final String name;
  final String email;
  final String department;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'department': department,
    };
  }
}
```

---

## 5. IMPLEMENTASI SERVICE DAN MANIPULASI DATA

### 5.1 Service User (`lib/services/api_service.dart`)
Menangani seluruh siklus hidup data pengguna dengan persistensi file JSON lokal dan SharedPreferences:

1. **GET (Semua Data):** `ApiService.getUsers()` membaca seluruh koleksi data pengguna.
2. **GET (Per ID):** `ApiService.getUser(int id)` mencari objek pengguna dengan ID tertentu.
3. **POST (Tambah Pengguna):** `ApiService.createUser(name, email)` membuat objek pengguna baru dengan ID yang dikalkulasikan secara otomatis berdasarkan rumus NIM (`NimConfig.idUser` = `1628`).
4. **PUT (Perbarui Data):** `ApiService.updateUser(int id, name, email)` mengganti nilai nama dan email pengguna secara utuh.
5. **PATCH (Perbarui Sebagian Data):** `ApiService.patchUser(int id, name)` memperbarui nama pengguna dengan menyisipkan sufiks teks spesifik ` - Flutter Developer`.
6. **DELETE (Hapus Pengguna):** `ApiService.deleteUser(int id)` menghapus record data pengguna berdasarkan ID yang dituju.

### 5.2 Service Admin (`lib/services/admin_service.dart`)
Dibuat pada berkas terpisah untuk memfasilitasi kebutuhan entitas Admin:

1. **Inisialisasi Data Default:**
   Data awal admin disusun dengan penomoran ID terhitung mulai dari rumus $792 + N$ ($921$).
   * Record 1: ID `921` — Andi Pratama (Akademik)
   * Record 2: ID `922` — Bunga Lestari (Keuangan)
   * Record 3: ID `923` — Citra Dewi (IT Support)
   * Record 4: ID `924` — Dimas Saputra (SDM)
   * Record 5: ID `925` — Eka Nugraha (Umum)

2. **Method `getAdmins()`:**
   Mengambil seluruh daftar data admin dalam bentuk `Future<List<Admin>>`.
   ```dart
   static Future<List<Admin>> getAdmins() async {
     await Future.delayed(const Duration(milliseconds: 200));
     final data = await _readJsonData();
     return data
         .whereType<Map>()
         .map((e) => Admin.fromJson(Map<String, dynamic>.from(e)))
         .toList();
   }
   ```

3. **Method `getAdmin(int id)`:**
   Mengambil satu record admin berdasarkan parameter ID. Jika ID tidak ditemukan, melempar pesan perkecualian (*Exception*).
   ```dart
   static Future<Admin> getAdmin(int id) async {
     await Future.delayed(const Duration(milliseconds: 200));
     final data = await _readJsonData();
     for (final element in data) {
       if (element is Map && element['id']?.toString() == id.toString()) {
         return Admin.fromJson(Map<String, dynamic>.from(element));
       }
     }
     throw Exception('Data admin dengan ID $id tidak ditemukan');
   }
   ```

4. **Method `deleteAdmin(int id)`:**
   Mencari indeks admin berdasarkan ID yang dipilih, menghapus data dari memori/penyimpanan, lalu memperbarui berkas JSON secara asinkron. Mengembalikan nilai boolean `true` apabila berhasil.
   ```dart
   static Future<bool> deleteAdmin(int id) async {
     await Future.delayed(const Duration(milliseconds: 200));
     final data = await _readJsonData();
     final index = data.indexWhere(
       (e) => e is Map && e['id']?.toString() == id.toString(),
     );
     if (index == -1) return false;
     data.removeAt(index);
     await _writeJsonData(data);
     return true;
   }
   ```

---

## 6. IMPLEMENTASI TAMPILAN ANTARMUKA DAN HASIL PENGUJIAN

### 6.1 Desain Antarmuka Utama (`RootScreen`)
Aplikasi mengadopsi navigasi `NavigationBar` di bagian bawah yang membagi area kerja menjadi dua tab utama:
* **Tab Pengguna (User):** Menampilkan daftar pengguna, akses ke layar detail pengguna, dan tombol aksi mengambang (*Floating Action Button*) "Test API".
* **Tab Admin:** Menampilkan daftar admin, tombol hapus cepat, dan navigasi ke rincian admin.

---

### 6.2 Hasil Pengujian Tampilan dan Fungsionalitas

#### A. Pengujian Halaman Detail Pengguna (User Detail)
Menampilkan rincian data pengguna setelah pengguna memilih salah satu item pada daftar pengguna.
* **ID:** `1`
* **Nama:** Leanne Graham
* **Email:** Sincere@april.biz
* **Kota:** Gwenborough

```text
+-------------------------------------------------------------+
| [TEMPAT SCREENSHOT: TAMPILAN DETAIL PENGGUNA]               |
| File: Detail Pengguna (ID, Nama, Email, Kota)               |
+-------------------------------------------------------------+
```

#### B. Pengujian Halaman Detail Admin (Admin Detail)
Menampilkan rincian atribut data admin dengan ID yang terhitung dari rumus identitas NIM.
* **ID:** `921` (Hasil kalkulasi: $792 + 129$)
* **Nama:** Andi Pratama
* **Email:** andi.pratama@kampus.ac.id
* **Departemen:** Akademik
* **Aksi:** Tombol "Hapus Admin"

```text
+-------------------------------------------------------------+
| [TEMPAT SCREENSHOT: TAMPILAN DETAIL ADMIN]                  |
| File: Detail Admin (ID 921, Nama, Email, Departemen)        |
+-------------------------------------------------------------+
```

#### C. Pengujian Operasi Penghapusan Admin (`deleteAdmin`)
Proses penghapusan admin dapat dieksekusi melalui ikon sampah pada daftar utama maupun tombol merah pada halaman detail.
1. Pengguna menekan tombol "Hapus Admin".
2. Sistem memunculkan jendela dialog konfirmasi konfirmasi pembatalan/penghapusan.
3. Setelah dikonfirmasi, fungsi `AdminService.deleteAdmin(921)` dijalankan.
4. Sistem memunculkan notifikasi pesan *SnackBar* ("Admin berhasil dihapus") dan data admin bersangkutan langsung hilang dari tampilan daftar.

```text
+-------------------------------------------------------------+
| [TEMPAT SCREENSHOT: DIALOG KONFIRMASI & NOTIFIKASI HAPUS]   |
| File: Dialog Hapus Admin dan SnackBar Berhasil              |
+-------------------------------------------------------------+
```

#### D. Pengujian Operasi CRUD User Melalui "API Method Tester"
Pada layar pengujian interaktif `ApiTesterScreen`, dilakukan verifikasi terhadap kelima metode HTTP:

| Metode | Parameter Masukan | Deskripsi & Hasil Operasi |
|---|---|---|
| **GET** | User ID: `1` | Mengambil data pengguna ID 1 dan menampilkan struktur JSON lengkap. |
| **POST** | Name: Budi, Email: budi@mail.com | Menambahkan pengguna baru dengan ID otomatis berbasis NIM: **1628** ($1499 + 129$). |
| **PUT** | User ID: `1628`, Name & Email Baru | Mengganti seluruh data atribut nama dan email pada ID 1628. |
| **PATCH** | User ID: `1628`, Name: Budi | Memperbarui nama menjadi: `Budi - Flutter Developer`. |
| **DELETE** | User ID: `1628` | Menghapus pengguna ID 1628 dari sistem penyimpanan data. |

```text
+-------------------------------------------------------------+
| [TEMPAT SCREENSHOT: LAYAR PENGUJIAN API METHOD TESTER]      |
| File: Hasil Response JSON dari Pengujian POST/PATCH/DELETE  |
+-------------------------------------------------------------+
```

---

## 7. KESIMPULAN

Berdasarkan hasil praktikum yang telah diselesaikan:
1. Pemisahan arsitektur antara entitas `User` (`user_model.dart`, `api_service.dart`) dan entitas `Admin` (`admin.dart`, `admin_service.dart`) telah berhasil diimplementasikan sesuai standar modularitas Flutter.
2. Perhitungan nilai variabel $N = 129$ dari pergeseran angka tengah tiga digit terakhir NIM (`20240801192` $\rightarrow$ `192` $\rightarrow$ `129`) telah diterapkan secara akurat pada penetapan ID User ($1628$) dan ID Admin ($921$).
3. Seluruh fungsi manipulasi data entitas User (GET, POST, PUT, PATCH dengan imbuhan `- Flutter Developer`, DELETE) dan entitas Admin (`getAdmins`, `getAdmin`, `deleteAdmin`) telah teruji dan berjalan normal tanpa kendala.
4. Antarmuka pengguna berhasil menyajikan informasi secara terstruktur, dilengkapi dengan mekanisme konfirmasi dialog dan penanganan respon transaksional yang andal.

---
*Laporan Praktikum diselesaikan secara mandiri sebagai dokumentasi tugas akademik.*
