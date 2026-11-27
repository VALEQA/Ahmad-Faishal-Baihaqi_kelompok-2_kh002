import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pert8/config/nim_config.dart';
import 'package:pert8/services/admin_service.dart';
import 'package:pert8/services/api_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CRUD User', () {
    test('POST membuat user dengan ID dari NIM (1628)', () async {
      final created = await ApiService.createUser('Andi', 'andi@mail.com');

      expect(created['id'], NimConfig.idUser);
      expect(created['id'], 1628);
      expect(created['name'], 'Andi');
      expect(created['email'], 'andi@mail.com');

      final detail = await ApiService.getUser(1628);
      expect(detail['name'], 'Andi');
    });

    test('GET menolak ID yang tidak ada', () async {
      expect(
        () => ApiService.getUser(9999),
        throwsA(isA<Exception>()),
      );
    });

    test('PUT mengganti nama dan email', () async {
      await ApiService.createUser('Andi', 'andi@mail.com');
      final updated = await ApiService.updateUser(
        1628,
        'Andi Pratama',
        'andi.pratama@mail.com',
      );

      expect(updated['name'], 'Andi Pratama');
      expect(updated['email'], 'andi.pratama@mail.com');
    });

    test('PATCH hanya mengubah nama', () async {
      await ApiService.createUser('Andi', 'andi@mail.com');
      final patched = await ApiService.patchUser(
        1628,
        'Andi - Flutter Developer',
      );

      expect(patched['name'], 'Andi - Flutter Developer');
      expect(patched['email'], 'andi@mail.com');
    });

    test('DELETE menghapus user berdasarkan ID', () async {
      await ApiService.createUser('Andi', 'andi@mail.com');

      expect(await ApiService.deleteUser(1628), isTrue);
      expect(await ApiService.deleteUser(1628), isFalse);
      expect(() => ApiService.getUser(1628), throwsA(isA<Exception>()));
    });
  });

  group('Admin', () {
    test('ID Admin = 792 + N = 921 dan data awal tersedia', () async {
      final admins = await AdminService.getAdmins();

      expect(admins, isNotEmpty);
      expect(admins.first.id, 921);
      expect(admins.first.department, isNotEmpty);
    });

    test('getAdmin mengambil satu data berdasarkan ID', () async {
      final admin = await AdminService.getAdmin(922);

      expect(admin.id, 922);
      expect(admin.name, 'Bunga Lestari');
    });

    test('deleteAdmin menghapus data berdasarkan ID', () async {
      expect(await AdminService.deleteAdmin(921), isTrue);

      final admins = await AdminService.getAdmins();
      expect(admins.any((a) => a.id == 921), isFalse);
      expect(admins.length, 4);
    });
  });
}
