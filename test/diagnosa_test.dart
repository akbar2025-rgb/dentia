import 'package:flutter_test/flutter_test.dart';
import 'package:sistem_pakar_gigi/data/basis_pengetahuan.dart';
import 'package:sistem_pakar_gigi/data/bobot_bwm.dart';
import 'package:sistem_pakar_gigi/logic/diagnosa.dart';

void main() {
  group('Basis pengetahuan', () {
    test('berisi 43 gejala, 21 penyakit, dan 21 aturan', () {
      expect(gejala.length, 43);
      expect(penyakit.length, 21);
      expect(basisAturan.length, 21);
    });

    test('setiap penyakit punya tepat satu aturan dan bobot BWM', () {
      expect(basisAturan.map((a) => a.penyakit).toSet(), penyakit.keys.toSet());
      expect(bobotBwm.keys.toSet(), penyakit.keys.toSet());
    });

    test('setiap premis aturan punya bobot BWM', () {
      for (final aturan in basisAturan) {
        final bobot = bobotBwm[aturan.penyakit]!.bobot;
        expect(bobot.keys.toSet(), aturan.premis.toSet());
      }
    });

    test('bobot tiap penyakit berjumlah 1 dan konsisten', () {
      for (final entry in bobotBwm.entries) {
        final total = entry.value.bobot.values.fold<double>(
          0,
          (jumlah, bobot) => jumlah + bobot,
        );
        expect(total, closeTo(1, 1e-9), reason: entry.key);
        expect(entry.value.konsisten, isTrue, reason: entry.key);
        expect(entry.value.cr, lessThanOrEqualTo(0.1), reason: entry.key);
      }
    });

    test('kelompok gejala mencakup seluruh gejala tepat sekali', () {
      final semua = kelompokGejala.expand((k) => k.kode).toList();
      expect(semua.length, gejala.length);
      expect(semua.toSet(), gejala.keys.toSet());
    });

    test('semua kode gejala pada aturan dikenal', () {
      for (final aturan in basisAturan) {
        for (final premis in aturan.premis) {
          expect(gejala.containsKey(premis), isTrue);
        }
      }
    });
  });

  group('Diagnosa', () {
    test('tanpa gejala tidak menghasilkan apa pun', () {
      expect(jalankanDiagnosa({}), isEmpty);
    });

    test('G12 dan G13 menghasilkan P1, P10, dan P15 berurutan', () {
      final hasil = jalankanDiagnosa({'G12', 'G13'});

      expect(hasil.map((h) => h.penyakit.kode).toList(), ['P1', 'P10', 'P15']);

      final p1 = hasil[0];
      expect(p1.penyakit.nama, 'Pulpitis Reversibel');
      expect(p1.aturan.id, 'R1');
      expect(p1.status, StatusDiagnosa.kemungkinan);
      expect(p1.keyakinan, closeTo(55.777778, 1e-5));
      expect(p1.skorBwm, closeTo(0.5, 1e-12));
      expect(p1.rasioCocok, closeTo(2 / 3, 1e-12));
      expect(p1.jumlahCocok, 2);
      expect(p1.jumlahPremis, 3);
      expect(p1.gejalaCocok, ['G12', 'G13']);
      expect(p1.gejalaTidak, ['G36']);

      expect(hasil[1].penyakit.kode, 'P10');
      expect(hasil[1].keyakinan, closeTo(33.1004, 1e-4));
      expect(hasil[1].status, StatusDiagnosa.kurangMungkin);

      expect(hasil[2].penyakit.kode, 'P15');
      expect(hasil[2].keyakinan, closeTo(32.3810, 1e-4));
      expect(hasil[2].status, StatusDiagnosa.kurangMungkin);
    });

    test('seluruh premis R1 membuat P1 terbukti dengan 100 persen', () {
      final hasil = jalankanDiagnosa({'G12', 'G13', 'G36'});
      final p1 = hasil.first;

      expect(p1.penyakit.kode, 'P1');
      expect(p1.status, StatusDiagnosa.terbukti);
      expect(p1.keyakinan, closeTo(100, 1e-9));
      expect(p1.skorBwm, closeTo(1, 1e-9));
      expect(p1.rasioCocok, 1);
    });

    test('G33 dan G7 menghasilkan P4 lalu P2', () {
      final hasil = jalankanDiagnosa({'G33', 'G7'});

      expect(hasil.map((h) => h.penyakit.kode).toList(), ['P4', 'P2']);

      final p4 = hasil[0];
      expect(p4.status, StatusDiagnosa.kurangMungkin);
      expect(p4.keyakinan, closeTo(48.8001, 1e-4));
      expect(p4.skorBwm, closeTo(0.645161, 1e-6));
      expect(p4.rasioCocok, 0.5);

      expect(hasil[1].keyakinan, closeTo(20.0, 1e-9));
      expect(hasil[1].skorBwm, closeTo(0.2, 1e-9));
    });

    test('hasil terbukti diurutkan sebelum kemungkinan', () {
      final hasil = jalankanDiagnosa({'G12', 'G13', 'G25', 'G26'});
      expect(hasil.first.penyakit.kode, 'P3');
      expect(hasil.first.status, StatusDiagnosa.terbukti);
      expect(hasil[1].penyakit.kode, 'P1');
      expect(hasil[1].status, StatusDiagnosa.kemungkinan);
    });
  });
}
