import '../data/basis_pengetahuan.dart';
import '../data/bobot_bwm.dart';
import '../models/aturan.dart';
import '../models/penyakit.dart';
import 'fuzzy_tsukamoto.dart';

const double ambangKeyakinan = 50.0;

enum StatusDiagnosa { terbukti, kemungkinan, kurangMungkin }

extension StatusDiagnosaLabel on StatusDiagnosa {
  String get label => switch (this) {
    StatusDiagnosa.terbukti => 'Terbukti',
    StatusDiagnosa.kemungkinan => 'Kemungkinan',
    StatusDiagnosa.kurangMungkin => 'Kurang mungkin',
  };

  int get urutan => switch (this) {
    StatusDiagnosa.terbukti => 0,
    StatusDiagnosa.kemungkinan => 1,
    StatusDiagnosa.kurangMungkin => 2,
  };
}

class HasilDiagnosa {
  const HasilDiagnosa({
    required this.penyakit,
    required this.aturan,
    required this.status,
    required this.keyakinan,
    required this.skorBwm,
    required this.rasioCocok,
    required this.gejalaCocok,
    required this.gejalaTidak,
    required this.fuzzy,
  });

  final Penyakit penyakit;
  final Aturan aturan;
  final StatusDiagnosa status;
  final double keyakinan;
  final double skorBwm;
  final double rasioCocok;
  final List<String> gejalaCocok;
  final List<String> gejalaTidak;
  final HasilFuzzy fuzzy;

  int get jumlahCocok => gejalaCocok.length;
  int get jumlahPremis => aturan.premis.length;
}

int _nomorKode(String kode) {
  return int.tryParse(kode.replaceFirst(RegExp(r'^[A-Z]+'), '')) ?? 0;
}

List<HasilDiagnosa> jalankanDiagnosa(Set<String> gejalaDialami) {
  final hasil = <HasilDiagnosa>[];

  for (final aturan in basisAturan) {
    final cocok = aturan.premis.where(gejalaDialami.contains).toList();
    if (cocok.isEmpty) continue;

    final bobot = bobotBwm[aturan.penyakit]!.bobot;
    final skorBwm = cocok.fold<double>(
      0,
      (jumlah, kode) => jumlah + (bobot[kode] ?? 0),
    );
    final rasioCocok = cocok.length / aturan.premis.length;
    final fuzzy = inferTsukamoto(rasioCocok, skorBwm);
    final terbukti = cocok.length == aturan.premis.length;
    final status = terbukti
        ? StatusDiagnosa.terbukti
        : fuzzy.z >= ambangKeyakinan
        ? StatusDiagnosa.kemungkinan
        : StatusDiagnosa.kurangMungkin;

    hasil.add(
      HasilDiagnosa(
        penyakit: penyakit[aturan.penyakit]!,
        aturan: aturan,
        status: status,
        keyakinan: fuzzy.z,
        skorBwm: skorBwm,
        rasioCocok: rasioCocok,
        gejalaCocok: cocok,
        gejalaTidak: aturan.premis
            .where((kode) => !cocok.contains(kode))
            .toList(),
        fuzzy: fuzzy,
      ),
    );
  }

  hasil.sort((a, b) {
    final perStatus = a.status.urutan.compareTo(b.status.urutan);
    if (perStatus != 0) return perStatus;

    final perKeyakinan = b.keyakinan.compareTo(a.keyakinan);
    if (perKeyakinan != 0) return perKeyakinan;

    final perCocok = b.jumlahCocok.compareTo(a.jumlahCocok);
    if (perCocok != 0) return perCocok;

    return _nomorKode(a.penyakit.kode).compareTo(_nomorKode(b.penyakit.kode));
  });

  return hasil;
}
