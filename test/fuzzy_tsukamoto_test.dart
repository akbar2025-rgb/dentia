import 'package:flutter_test/flutter_test.dart';
import 'package:sistem_pakar_gigi/logic/fuzzy_tsukamoto.dart';

void main() {
  group('Fungsi keanggotaan', () {
    test('X Sedikit menurun dari 1 ke 0', () {
      expect(muXSedikit(0.2), 1);
      expect(muXSedikit(0.5), closeTo(0.5, 1e-12));
      expect(muXSedikit(0.8), 0);
    });

    test('X Sedang berbentuk segitiga', () {
      expect(muXSedang(0.25), 0);
      expect(muXSedang(0.5), 1);
      expect(muXSedang(0.75), closeTo(0.5, 1e-12));
      expect(muXSedang(1), 0);
    });

    test('W dan Z memakai batas sesuai notebook', () {
      expect(muWRendah(0.3), 1);
      expect(muWRendah(0.6), 0);
      expect(muWTinggi(0.4), 0);
      expect(muWTinggi(1), 1);
      expect(muZKecil(20), 1);
      expect(muZKecil(60), 0);
      expect(muZBesar(100), 1);
    });
  });

  group('Inferensi Tsukamoto', () {
    test('x 0,5 dan w 0,5 menghasilkan 57,5556', () {
      final hasil = inferTsukamoto(0.5, 0.5);
      expect(hasil.z, closeTo(57.555556, 1e-5));
      expect(hasil.aktif.length, 6);
    });

    test('x 0,75 dan w 0,4 menghasilkan 57,5', () {
      expect(inferTsukamoto(0.75, 0.4).z, closeTo(57.5, 1e-9));
    });

    test('x 2/3 dan w 0,6 menghasilkan 58,4848', () {
      expect(inferTsukamoto(2 / 3, 0.6).z, closeTo(58.484848, 1e-5));
    });

    test('x 1/3 dan w 0,25 menghasilkan 32,3810', () {
      expect(inferTsukamoto(1 / 3, 0.25).z, closeTo(32.380952, 1e-5));
    });

    test('input minimum hanya menyalakan satu rule', () {
      final hasil = inferTsukamoto(0.2, 0.1);
      expect(hasil.aktif.length, 1);
      expect(hasil.z, closeTo(20.0, 1e-9));
    });

    test('semua gejala cocok menghasilkan 100 persen', () {
      expect(inferTsukamoto(1, 1).z, closeTo(100, 1e-9));
    });

    test('rule dengan alfa 0 tidak masuk daftar aktif', () {
      final hasil = inferTsukamoto(1, 1);
      expect(hasil.aktif.length, 1);
      expect(hasil.aktif.single.aturan.z, 'Besar');
      expect(hasil.aktif.single.alfa, 1);
    });
  });

  group('Fuzzifikasi', () {
    test('derajat keanggotaan X dihitung untuk semua himpunan', () {
      final nilai = fuzzifikasiX(0.5);
      expect(nilai.keys, ['Sedikit', 'Sedang', 'Banyak']);
      expect(nilai['Sedikit'], closeTo(0.5, 1e-12));
      expect(nilai['Sedang'], 1);
      expect(nilai['Banyak'], 0);
    });

    test('derajat keanggotaan W dihitung untuk semua himpunan', () {
      final nilai = fuzzifikasiW(0.5);
      expect(nilai['Rendah'], closeTo(0.333333, 1e-5));
      expect(nilai['Sedang'], 1);
      expect(nilai['Tinggi'], closeTo(0.166667, 1e-5));
    });
  });
}
