/// Konfigurasi angka berdasarkan NIM.
///
/// Aturan tugas: ambil 3 digit terakhir NIM sebagai dasar, lalu angka
/// tengah digeser ke belakang.
///   NIM 202312345 -> 3 digit terakhir "345" -> N = 354
///   NIM 20240801192 -> 3 digit terakhir "192" -> N = 129
class NimConfig {
  static const String nim = '20240801192';

  /// 3 digit terakhir NIM, contoh: "192".
  static String get tigaDigitTerakhir => nim.substring(nim.length - 3);

  /// N = digit ke-1, digit ke-3, digit ke-2 (angka tengah digeser ke belakang).
  static int get n {
    final t = tigaDigitTerakhir;
    return int.parse('${t[0]}${t[2]}${t[1]}');
  }

  /// ID User = 1499 + N
  static int get idUser => 1499 + n;

  /// ID Admin = 792 + N
  static int get idAdmin => 792 + n;
}
