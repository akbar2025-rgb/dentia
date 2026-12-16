class Aturan {
  const Aturan({
    required this.id,
    required this.premis,
    required this.penyakit,
  });

  final String id;
  final List<String> premis;
  final String penyakit;

  String get teksIfThen => 'IF ${premis.join(' AND ')} THEN $penyakit';
}
