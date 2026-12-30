import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridho_apps/main.dart';

void main() {
  testWidgets('Halaman Login menampilkan form dan memvalidasi input kosong', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const RidhoApps(isLoggedIn: false, namaPengguna: 'Muhamad Ridho'),
    );

    expect(find.text('ridho_apps'), findsOneWidget);
    expect(find.text('Berita Kampus & Teknologi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    // Tekan tombol Masuk saat form masih kosong
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Username tidak boleh kosong'), findsOneWidget);
    expect(find.text('Password tidak boleh kosong'), findsOneWidget);
  });

  testWidgets('Validasi password minimal 6 karakter bekerja di Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const RidhoApps(isLoggedIn: false, namaPengguna: 'Muhamad Ridho'),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'ridho');
    await tester.enterText(fields.at(1), '123');
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Password minimal 6 karakter'), findsOneWidget);
  });
}
