import 'dart:math' as math;

typedef FungsiKeanggotaan = double Function(double);

class AturanFuzzy {
  const AturanFuzzy({required this.x, required this.w, required this.z});

  final String x;
  final String w;
  final String z;
}

class AturanFuzzyAktif {
  const AturanFuzzyAktif({
    required this.aturan,
    required this.alfa,
    required this.z,
  });

  final AturanFuzzy aturan;
  final double alfa;
  final double z;
}

class HasilFuzzy {
  const HasilFuzzy({required this.z, required this.aktif});

  final double z;
  final List<AturanFuzzyAktif> aktif;
}

double _turun(double x, double a, double b) {
  if (x <= a) return 1;
  if (x >= b) return 0;
  return (b - x) / (b - a);
}

double _naik(double x, double a, double b) {
  if (x <= a) return 0;
  if (x >= b) return 1;
  return (x - a) / (b - a);
}

double _segitiga(double x, double a, double m, double b) {
  if (x <= a || x >= b) return 0;
  return x <= m ? (x - a) / (m - a) : (b - x) / (b - m);
}

double muXSedikit(double x) => _turun(x, 0.25, 0.75);
double muXSedang(double x) => _segitiga(x, 0.25, 0.50, 1.00);
double muXBanyak(double x) => _naik(x, 0.50, 1.00);

double muWRendah(double w) => _turun(w, 0.30, 0.60);
double muWSedang(double w) => _segitiga(w, 0.30, 0.50, 0.70);
double muWTinggi(double w) => _naik(w, 0.40, 1.00);

double muZKecil(double z) => _turun(z, 20.0, 60.0);
double muZSedang(double z) => _naik(z, 30.0, 80.0);
double muZBesar(double z) => _naik(z, 60.0, 100.0);

double zKecil(double alfa) => 60.0 - 40.0 * alfa;
double zSedang(double alfa) => 30.0 + 50.0 * alfa;
double zBesar(double alfa) => 60.0 + 40.0 * alfa;

const List<AturanFuzzy> aturanFuzzy = [
  AturanFuzzy(x: 'Sedikit', w: 'Rendah', z: 'Kecil'),
  AturanFuzzy(x: 'Sedikit', w: 'Sedang', z: 'Kecil'),
  AturanFuzzy(x: 'Sedikit', w: 'Tinggi', z: 'Sedang'),
  AturanFuzzy(x: 'Sedang', w: 'Rendah', z: 'Kecil'),
  AturanFuzzy(x: 'Sedang', w: 'Sedang', z: 'Sedang'),
  AturanFuzzy(x: 'Sedang', w: 'Tinggi', z: 'Sedang'),
  AturanFuzzy(x: 'Banyak', w: 'Rendah', z: 'Sedang'),
  AturanFuzzy(x: 'Banyak', w: 'Sedang', z: 'Besar'),
  AturanFuzzy(x: 'Banyak', w: 'Tinggi', z: 'Besar'),
];

final Map<String, FungsiKeanggotaan> fungsiX = {
  'Sedikit': muXSedikit,
  'Sedang': muXSedang,
  'Banyak': muXBanyak,
};

final Map<String, FungsiKeanggotaan> fungsiW = {
  'Rendah': muWRendah,
  'Sedang': muWSedang,
  'Tinggi': muWTinggi,
};

final Map<String, FungsiKeanggotaan> fungsiZ = {
  'Kecil': muZKecil,
  'Sedang': muZSedang,
  'Besar': muZBesar,
};

final Map<String, FungsiKeanggotaan> inversZ = {
  'Kecil': zKecil,
  'Sedang': zSedang,
  'Besar': zBesar,
};

Map<String, double> fuzzifikasiX(double x) => {
  for (final entry in fungsiX.entries) entry.key: entry.value(x),
};

Map<String, double> fuzzifikasiW(double w) => {
  for (final entry in fungsiW.entries) entry.key: entry.value(w),
};

HasilFuzzy inferTsukamoto(double x, double w) {
  final aktif = <AturanFuzzyAktif>[];
  for (final aturan in aturanFuzzy) {
    final alfa = math.min(fungsiX[aturan.x]!(x), fungsiW[aturan.w]!(w));
    if (alfa > 0) {
      aktif.add(
        AturanFuzzyAktif(
          aturan: aturan,
          alfa: alfa,
          z: inversZ[aturan.z]!(alfa),
        ),
      );
    }
  }

  if (aktif.isEmpty) {
    return const HasilFuzzy(z: 0, aktif: []);
  }

  final totalAlfa = aktif.fold<double>(0, (jumlah, a) => jumlah + a.alfa);
  final totalAlfaZ = aktif.fold<double>(
    0,
    (jumlah, a) => jumlah + a.alfa * a.z,
  );
  return HasilFuzzy(z: totalAlfaZ / totalAlfa, aktif: aktif);
}
