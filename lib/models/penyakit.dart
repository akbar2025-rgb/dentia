enum AreaAnatomi {
  pulpa,
  dentin,
  email,
  gusi,
  periapikal,
  periodontal,
  permukaan,
  mukosa,
  oklusi,
}

class Penyakit {
  const Penyakit({
    required this.kode,
    required this.nama,
    required this.icd10,
    required this.icd11,
    required this.kategori,
    required this.deskripsi,
    required this.solusi,
    required this.area,
  });

  final String kode;
  final String nama;
  final String icd10;
  final String icd11;
  final String kategori;
  final String deskripsi;
  final String solusi;
  final Set<AreaAnatomi> area;
}
