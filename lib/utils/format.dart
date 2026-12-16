String angkaDesimal(double nilai, {int desimal = 3}) {
  return nilai.toStringAsFixed(desimal).replaceAll('.', ',');
}

String persen(double nilai, {int desimal = 1}) {
  return '${angkaDesimal(nilai, desimal: desimal)}%';
}
