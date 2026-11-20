// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Direktori Mahasiswa';

  @override
  String get userTab => 'Pengguna';

  @override
  String get adminTab => 'Admin';

  @override
  String get detailTitle => 'Detail Pengguna';

  @override
  String get adminDetailTitle => 'Detail Admin';

  @override
  String get email => 'Email';

  @override
  String get city => 'Kota';

  @override
  String get language => 'Bahasa';

  @override
  String get errorMessage => 'Gagal mengambil data';

  @override
  String get retry => 'Coba lagi';

  @override
  String get noData => 'Tidak ada data ditemukan';

  @override
  String get idLabel => 'ID';

  @override
  String get nameLabel => 'Nama';

  @override
  String get department => 'Departemen';

  @override
  String get deleteAdmin => 'Hapus Admin';

  @override
  String get deleteConfirm => 'Yakin ingin menghapus data admin ini?';

  @override
  String get deleteSuccess => 'Data admin berhasil dihapus';

  @override
  String get deleteFailed => 'Gagal menghapus data admin';

  @override
  String get cancel => 'Batal';

  @override
  String get delete => 'Hapus';
}
