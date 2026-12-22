import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sistem_pakar_gigi/main.dart';
import 'package:sistem_pakar_gigi/widgets/sketchfab_embed.dart';

Future<void> _bukaAplikasi(WidgetTester tester) async {
  await tester.pumpWidget(const SistemPakarGigiApp());
  await tester.pumpAndSettle();
}

Future<void> _bukaPencarian(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.byKey(const Key('cari-gejala')),
    300,
    scrollable: find.byType(Scrollable).first,
    maxScrolls: 30,
  );
  await tester.pumpAndSettle();
}

Future<void> _pilihGejala(WidgetTester tester, String kode) async {
  await _bukaPencarian(tester);
  await tester.enterText(find.byKey(const Key('cari-gejala')), kode);
  await tester.pumpAndSettle();
  final tile = find.byKey(Key('gejala-$kode'));
  expect(tile, findsOneWidget);
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('layar awal menampilkan basis gejala dan tombol nonaktif', (
    tester,
  ) async {
    await _bukaAplikasi(tester);

    expect(find.text('Sistem Pakar Gigi', findRichText: true), findsOneWidget);
    expect(
      find.text('Backward Chaining · BWM · Fuzzy Tsukamoto'),
      findsOneWidget,
    );
    expect(find.text('0 gejala dipilih'), findsOneWidget);
    expect(find.text('Pilih minimal satu gejala'), findsOneWidget);
    expect(find.byKey(const Key('buka-anatomi')), findsOneWidget);
    expect(find.text('Anatomi gigi'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('gejala-G1')),
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    expect(find.byKey(const Key('gejala-G1')), findsOneWidget);

    final tombol = tester.widget<FilledButton>(
      find.byKey(const Key('diagnosa-button')),
    );
    expect(tombol.onPressed, isNull);
  });

  testWidgets('pencarian tanpa hasil menampilkan keadaan kosong', (
    tester,
  ) async {
    await _bukaAplikasi(tester);

    await tester.scrollUntilVisible(
      find.byKey(const Key('cari-gejala')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('cari-gejala')),
      'gejala yang tidak ada',
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Gejala tidak ditemukan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Gejala tidak ditemukan'), findsOneWidget);

    await tester.tap(find.text('Hapus pencarian'));
    await tester.pumpAndSettle();

    expect(find.text('Gejala tidak ditemukan'), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const Key('gejala-G1')),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('gejala-G1')), findsOneWidget);
  });

  testWidgets('model anatomi tampil dan dapat diatur ulang', (tester) async {
    await _bukaAplikasi(tester);

    final kartu = find.byKey(const Key('buka-anatomi'));
    await tester.ensureVisible(kartu);
    await tester.pumpAndSettle();
    await tester.tap(kartu);
    await tester.pumpAndSettle();

    expect(find.text('Anatomi gigi'), findsOneWidget);
    expect(find.byType(SketchfabEmbed), findsOneWidget);

    await tester.drag(find.byType(SketchfabEmbed), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.byKey(const Key('reset-tampilan')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reset-tampilan')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SketchfabEmbed), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buka-anatomi')), findsOneWidget);
  });

  testWidgets('model anatomi tetap utuh pada layar sempit', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _bukaAplikasi(tester);
    expect(tester.takeException(), isNull);

    final kartu = find.byKey(const Key('buka-anatomi'));
    await tester.ensureVisible(kartu);
    await tester.pumpAndSettle();
    await tester.tap(kartu);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(SketchfabEmbed), const Offset(60, 12));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.byKey(const Key('reset-tampilan')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reset-tampilan')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Tentang model'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('alur pilih gejala, diagnosa, detail, dan kembali', (
    tester,
  ) async {
    await _bukaAplikasi(tester);

    await _pilihGejala(tester, 'G12');
    expect(find.text('1 gejala dipilih'), findsOneWidget);

    await _pilihGejala(tester, 'G13');
    expect(find.text('2 gejala dipilih'), findsOneWidget);

    await tester.tap(find.byKey(const Key('diagnosa-button')));
    await tester.pumpAndSettle();

    expect(find.text('Hasil diagnosis'), findsOneWidget);
    expect(find.text('Berdasarkan 2 gejala yang dipilih.'), findsOneWidget);
    expect(find.text('Pulpitis Reversibel'), findsOneWidget);
    expect(find.byKey(const Key('keyakinan-utama')), findsOneWidget);
    expect(find.text('55,8%'), findsOneWidget);
    expect(find.text('Kemungkinan'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('detail-utama')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('detail-utama')));
    await tester.pumpAndSettle();

    expect(find.text('Detail perhitungan'), findsOneWidget);
    expect(find.text('Pulpitis Reversibel'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Aturan R1'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('IF G12 AND G13 AND G36 THEN P1'), findsOneWidget);
    expect(find.text('Dialami'), findsNWidgets(2));
    expect(find.text('Tidak dialami'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('BWM (Best-Worst Method)'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Best: G36'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Konsisten (CR'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('xi*'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Hasil diagnosis'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Peringkat lainnya'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('hasil-item-P10')), findsOneWidget);
    expect(find.byKey(const Key('hasil-item-P15')), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('2 gejala dipilih'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reset-pilihan')));
    await tester.pumpAndSettle();
    expect(find.text('0 gejala dipilih'), findsOneWidget);

    final tombol = tester.widget<FilledButton>(
      find.byKey(const Key('diagnosa-button')),
    );
    expect(tombol.onPressed, isNull);
  });

  testWidgets('semua gejala rule terpenuhi berstatus terbukti', (tester) async {
    await _bukaAplikasi(tester);

    await _pilihGejala(tester, 'G12');
    await _pilihGejala(tester, 'G13');
    await _pilihGejala(tester, 'G36');

    await tester.tap(find.byKey(const Key('diagnosa-button')));
    await tester.pumpAndSettle();

    expect(find.text('Terbukti'), findsOneWidget);
    expect(find.text('100,0%'), findsOneWidget);
    expect(find.text('3 dari 3 gejala pada aturan cocok'), findsOneWidget);
  });

  testWidgets('lembar tentang metode dapat dibuka dan ditutup', (tester) async {
    await _bukaAplikasi(tester);

    await tester.tap(find.text('Tentang metode'));
    await tester.pumpAndSettle();

    expect(find.text('Arti status'), findsOneWidget);
    expect(find.text('Backward Chaining'), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    expect(find.text('Arti status'), findsNothing);

    await tester.tap(find.text('Tentang metode'));
    await tester.pumpAndSettle();
    expect(find.text('Arti status'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Arti status'), findsNothing);
  });

  testWidgets('tata letak tetap utuh pada layar sempit', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _bukaAplikasi(tester);
    expect(tester.takeException(), isNull);

    await _pilihGejala(tester, 'G12');
    await _pilihGejala(tester, 'G13');
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('diagnosa-button')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Hasil diagnosis'), findsOneWidget);
    expect(find.text('Pulpitis Reversibel'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('detail-utama')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('detail-utama')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Detail perhitungan'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('defuzzifikasi')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.textContaining('Konsisten (CR'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
