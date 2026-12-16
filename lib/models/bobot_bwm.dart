class BobotBwm {
  const BobotBwm({
    required this.best,
    required this.worst,
    required this.bo,
    required this.ow,
    required this.bobot,
    required this.xi,
    required this.aBw,
    required this.ci,
    required this.cr,
    required this.konsisten,
  });

  final String best;
  final String worst;
  final Map<String, double> bo;
  final Map<String, double> ow;
  final Map<String, double> bobot;
  final double xi;
  final double aBw;
  final double ci;
  final double cr;
  final bool konsisten;

  double bobotGejala(String kode) => bobot[kode] ?? 0;
}
