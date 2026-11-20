import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pert8/services/admin_service.dart';
import 'package:pert8/services/api_service.dart';

void main() {
  test('ApiService.getUsers mengembalikan data default', () async {
    SharedPreferences.setMockInitialValues({});
    final users = await ApiService.getUsers();
    expect(users.length, greaterThan(0));
  });

  test('AdminService.getAdmins mengembalikan data default', () async {
    SharedPreferences.setMockInitialValues({});
    final admins = await AdminService.getAdmins();
    expect(admins.first.id, 921);
  });
}
