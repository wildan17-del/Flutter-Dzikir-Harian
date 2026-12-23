import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dzikir_harian/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Halaman login tampil saat belum login', (tester) async {
    await tester.pumpWidget(const DzikirApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk untuk melanjutkan'), findsOneWidget);
    expect(find.text('Belum punya akun? '), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
  });

  testWidgets('Daftar → langsung masuk beranda', (tester) async {
    await tester.pumpWidget(const DzikirApp());
    await tester.pumpAndSettle();

    // Buka layar daftar.
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Akun'), findsOneWidget);

    // Isi form daftar.
    await tester.enterText(find.byType(TextField).at(0), 'wildan');
    await tester.enterText(find.byType(TextField).at(1), '1234');
    await tester.enterText(find.byType(TextField).at(2), '1234');
    await tester.tap(find.text('Daftar').last);
    await tester.pumpAndSettle();

    // Beranda tampil: tidak lagi di layar login/daftar.
    expect(find.text('Masuk untuk melanjutkan'), findsNothing);
    expect(find.text('Daftar Akun'), findsNothing);

    // Scroll ke bawah untuk lihat grid kategori.
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    // Grid kategori tampil.
    expect(find.text('Dzikir Pagi'), findsOneWidget);
    expect(find.text('Dzikir Petang'), findsOneWidget);
    expect(find.text('Sesudah Sholat'), findsOneWidget);
    expect(find.text('Dzikir Pilihan'), findsOneWidget);
  });

  testWidgets('Validasi form daftar: password tidak sama', (tester) async {
    await tester.pumpWidget(const DzikirApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'wildan');
    await tester.enterText(find.byType(TextField).at(1), '1234');
    await tester.enterText(find.byType(TextField).at(2), '5678');
    await tester.tap(find.text('Daftar').last);
    await tester.pumpAndSettle();

    expect(find.text('Password tidak sama'), findsOneWidget);
  });
}
