import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pert8/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Menunggu future service (timer + I/O nyata) lalu render ulang.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump();
    }
  }

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await settle(tester);
  }

  Future<void> openAdminTab(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.admin_panel_settings_outlined));
    await settle(tester);
  }

  testWidgets('menampilkan daftar User', (tester) async {
    await openApp(tester);

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Ervin Howell'), findsOneWidget);
  });

  testWidgets('tab Admin menampilkan daftar Admin', (tester) async {
    await openApp(tester);
    await openAdminTab(tester);

    expect(find.text('Andi Pratama'), findsOneWidget);
    expect(find.text('Bunga Lestari'), findsOneWidget);
    expect(find.textContaining('ID: 921'), findsWidgets);
  });

  testWidgets('detail Admin menampilkan seluruh properti', (tester) async {
    await openApp(tester);
    await openAdminTab(tester);

    await tester.tap(find.text('Andi Pratama'));
    await settle(tester);

    expect(find.text('Detail Admin'), findsOneWidget);
    expect(find.text('Akademik'), findsWidgets);
    expect(find.text('andi.pratama@kampus.ac.id'), findsOneWidget);
    expect(find.text('921'), findsOneWidget);
  });

  testWidgets('detail User menampilkan kota', (tester) async {
    await openApp(tester);

    await tester.tap(find.text('Leanne Graham'));
    await settle(tester);

    expect(find.text('Detail Pengguna'), findsOneWidget);
    expect(find.text('Gwenborough'), findsOneWidget);
  });

  testWidgets('hapus Admin mengurangi daftar Admin', (tester) async {
    await openApp(tester);
    await openAdminTab(tester);

    await tester.tap(find.text('Andi Pratama'));
    await settle(tester);

    await tester.tap(find.text('Hapus Admin'));
    await settle(tester);

    expect(find.textContaining('Yakin ingin menghapus'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Data admin berhasil dihapus'), findsOneWidget);
    expect(find.text('Andi Pratama'), findsNothing);
    expect(find.text('Bunga Lestari'), findsOneWidget);
  });
}
