import 'package:flutter_test/flutter_test.dart';

import 'package:pert8/config/nim_config.dart';
import 'package:pert8/models/admin.dart';

void main() {
  group('NimConfig (NIM 20240801192)', () {
    test('3 digit terakhir diambil dari NIM', () {
      expect(NimConfig.tigaDigitTerakhir, '192');
    });

    test('N dihitung dengan menggeser angka tengah ke belakang', () {
      // 192 -> 1 2 9 -> angka tengah (9) pindah ke belakang = 129
      expect(NimConfig.n, 129);
    });

    test('ID User = 1499 + N', () {
      expect(NimConfig.idUser, 1628);
    });

    test('ID Admin = 792 + N', () {
      expect(NimConfig.idAdmin, 921);
    });
  });

  group('Admin model', () {
    test('fromJson memetakan seluruh properti', () {
      final admin = Admin.fromJson({
        'id': 921,
        'name': 'Andi Pratama',
        'email': 'andi@kampus.ac.id',
        'department': 'Akademik',
      });

      expect(admin.id, 921);
      expect(admin.name, 'Andi Pratama');
      expect(admin.email, 'andi@kampus.ac.id');
      expect(admin.department, 'Akademik');
    });

    test('fromJson aman untuk data tidak lengkap', () {
      final admin = Admin.fromJson({'id': '922'});

      expect(admin.id, 922);
      expect(admin.name, '');
      expect(admin.email, '');
      expect(admin.department, '');
    });

    test('toJson menghasilkan map dengan 4 properti', () {
      final admin = Admin(
        id: 921,
        name: 'Andi Pratama',
        email: 'andi@kampus.ac.id',
        department: 'Akademik',
      );

      expect(admin.toJson(), {
        'id': 921,
        'name': 'Andi Pratama',
        'email': 'andi@kampus.ac.id',
        'department': 'Akademik',
      });
    });

    test('copyWith hanya mengubah field yang diberikan', () {
      final admin = Admin(
        id: 921,
        name: 'Andi',
        email: 'andi@kampus.ac.id',
        department: 'Akademik',
      );

      final updated = admin.copyWith(department: 'Keuangan');
      expect(updated.name, 'Andi');
      expect(updated.department, 'Keuangan');
    });
  });
}
