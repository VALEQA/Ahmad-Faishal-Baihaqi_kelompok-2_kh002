import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:io' as io;

import '../config/nim_config.dart';
import '../models/admin.dart';

/// Service untuk pengelolaan data Admin.
///
/// Pola penyimpanan mengikuti ApiService milik User: data disimpan pada
/// file JSON lokal (mobile/desktop) atau SharedPreferences (web) sehingga
/// GET, GET by ID, dan DELETE bekerja tanpa backend tambahan.
class AdminService {
  static const String fileName = 'admins.json';
  static const String webStorageKey = 'admins_json';

  /// Lokasi penyimpanan data Admin (untuk ditampilkan di UI).
  static Future<String> getJsonFilePath() async {
    if (kIsWeb) {
      return 'Browser LocalStorage (Web Chrome)\nKey: "$webStorageKey"';
    }
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$fileName';
  }

  static Future<io.File?> _getLocalFile() async {
    if (kIsWeb) return null;
    final directory = await getApplicationDocumentsDirectory();
    return io.File('${directory.path}/$fileName');
  }

  // Membaca data JSON Admin (kompatibel Web & Mobile)
  static Future<List<dynamic>> _readJsonData() async {
    final prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      final cachedJson = prefs.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        try {
          return jsonDecode(cachedJson) as List<dynamic>;
        } catch (_) {}
      }
      await prefs.setString(webStorageKey, jsonEncode(_defaultAdmins));
      return List<dynamic>.from(_defaultAdmins);
    }

    try {
      final file = await _getLocalFile();
      if (file != null && await file.exists()) {
        final contents = await file.readAsString();
        if (contents.trim().isNotEmpty) {
          return jsonDecode(contents) as List<dynamic>;
        }
      }

      if (file != null) {
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(_defaultAdmins),
        );
      }
      return List<dynamic>.from(_defaultAdmins);
    } catch (_) {
      final cachedJson = prefs.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        return jsonDecode(cachedJson) as List<dynamic>;
      }
      return List<dynamic>.from(_defaultAdmins);
    }
  }

  // Menyimpan seluruh data JSON Admin
  static Future<void> _writeJsonData(List<dynamic> admins) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(admins);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(webStorageKey, jsonString);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null) {
          await file.writeAsString(jsonString);
        }
      } catch (e) {
        debugPrint('Gagal menulis file lokal Admin: $e');
      }
    }
  }

  /// GET: mengambil seluruh data Admin.
  static Future<List<Admin>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final data = await _readJsonData();
    return data
        .whereType<Map>()
        .map((e) => Admin.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// GET: mengambil satu data Admin berdasarkan ID.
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

  /// DELETE: menghapus data Admin berdasarkan ID.
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final data = await _readJsonData();

    final index = data.indexWhere(
      (element) => element is Map && element['id']?.toString() == id.toString(),
    );

    if (index == -1) return false;

    data.removeAt(index);
    await _writeJsonData(data);
    return true;
  }

  /// Mengembalikan data Admin ke daftar awal.
  static Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(webStorageKey);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null && await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    await _writeJsonData(List<dynamic>.from(_defaultAdmins));
  }

  /// Data awal Admin. ID mengikuti rumus 792 + N dari NIM.
  static List<Map<String, dynamic>> get _defaultAdmins {
    final base = NimConfig.idAdmin;
    return [
      {
        'id': base,
        'name': 'Andi Pratama',
        'email': 'andi.pratama@kampus.ac.id',
        'department': 'Akademik',
      },
      {
        'id': base + 1,
        'name': 'Bunga Lestari',
        'email': 'bunga.lestari@kampus.ac.id',
        'department': 'Keuangan',
      },
      {
        'id': base + 2,
        'name': 'Citra Dewi',
        'email': 'citra.dewi@kampus.ac.id',
        'department': 'IT Support',
      },
      {
        'id': base + 3,
        'name': 'Dimas Saputra',
        'email': 'dimas.saputra@kampus.ac.id',
        'department': 'Sumber Daya Manusia',
      },
      {
        'id': base + 4,
        'name': 'Eka Nugraha',
        'email': 'eka.nugraha@kampus.ac.id',
        'department': 'Umum',
      },
    ];
  }
}
