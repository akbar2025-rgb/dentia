import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

class SeriFuzzy {
  const SeriFuzzy({
    required this.label,
    required this.warna,
    required this.fungsi,
  });

  final String label;
  final Color warna;
  final double Function(double) fungsi;
}

class GrafikKeanggotaan extends StatelessWidget {
  const GrafikKeanggotaan({
    super.key,
    required this.judul,
    required this.nilai,
    required this.maks,
    required this.seri,
  });

  final String judul;
  final double nilai;
  final double maks;
  final List<SeriFuzzy> seri;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: '$judul. Nilai saat ini ${angkaDesimal(nilai, desimal: 2)}.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(judul, style: textTheme.titleSmall)),
              Text(
                angkaDesimal(nilai, desimal: 2),
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.tealDeep,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 132,
            width: double.infinity,
            child: CustomPaint(
              painter: _PelukisGrafik(
                nilai: nilai.clamp(0.0, maks).toDouble(),
                maks: maks,
                seri: seri,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              for (final s in seri)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 14, height: 3, color: s.warna),
                    const SizedBox(width: 6),
                    Text(s.label, style: textTheme.bodySmall),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PelukisGrafik extends CustomPainter {
  _PelukisGrafik({required this.nilai, required this.maks, required this.seri});

  final double nilai;
  final double maks;
  final List<SeriFuzzy> seri;

  @override
  void paint(Canvas canvas, Size size) {
    const kiri = 30.0;
    const kanan = 12.0;
    const atas = 14.0;
    const bawah = 22.0;
    final plot = Rect.fromLTRB(
      kiri,
      atas,
      size.width - kanan,
      size.height - bawah,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    final sumbu = Paint()
      ..color = AppColors.outline.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    final garisBantu = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(plot.left, plot.top + plot.height / 2),
      Offset(plot.right, plot.top + plot.height / 2),
      garisBantu,
    );
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      sumbu,
    );
    canvas.drawLine(
      Offset(plot.left, plot.top),
      Offset(plot.left, plot.bottom),
      sumbu,
    );

    _tulisLabel(canvas, '1', Offset(plot.left - 18, plot.top - 5));
    _tulisLabel(
      canvas,
      '0,5',
      Offset(plot.left - 26, plot.top + plot.height / 2 - 5),
    );
    _tulisLabel(canvas, '0', Offset(plot.left - 18, plot.bottom - 5));
    _tulisLabel(canvas, '0', Offset(plot.left, plot.bottom + 4));
    final labelMaks = maks == maks.roundToDouble()
        ? maks.toStringAsFixed(0)
        : angkaDesimal(maks, desimal: 1);
    final tpMaks = _buatLabel(labelMaks);
    tpMaks.paint(canvas, Offset(plot.right - tpMaks.width, plot.bottom + 4));

    for (final s in seri) {
      final path = Path();
      final area = Path();
      const langkah = 120;
      for (var i = 0; i <= langkah; i++) {
        final x = maks * i / langkah;
        final y = s.fungsi(x).clamp(0.0, 1.0).toDouble();
        final dx = plot.left + plot.width * (i / langkah);
        final dy = plot.bottom - plot.height * y;
        if (i == 0) {
          path.moveTo(dx, dy);
          area.moveTo(dx, plot.bottom);
          area.lineTo(dx, dy);
        } else {
          path.lineTo(dx, dy);
          area.lineTo(dx, dy);
        }
      }
      area.lineTo(plot.right, plot.bottom);
      area.close();
      canvas.drawPath(area, Paint()..color = s.warna.withValues(alpha: 0.08));
      canvas.drawPath(
        path,
        Paint()
          ..color = s.warna
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final posisiX = plot.left + plot.width * (nilai / maks);
    _garisPutus(
      canvas,
      Offset(posisiX, plot.top),
      Offset(posisiX, plot.bottom),
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.5)
        ..strokeWidth = 1.4,
    );

    for (final s in seri) {
      final y = s.fungsi(nilai).clamp(0.0, 1.0).toDouble();
      final titik = Offset(posisiX, plot.bottom - plot.height * y);
      canvas.drawCircle(titik, 5, Paint()..color = AppColors.surface);
      canvas.drawCircle(titik, 3.2, Paint()..color = s.warna);
    }

    final tpNilai = _buatLabel(angkaDesimal(nilai, desimal: 2));
    final xLabel = posisiX + 4 + tpNilai.width > plot.right
        ? posisiX - 4 - tpNilai.width
        : posisiX + 4;
    tpNilai.paint(canvas, Offset(xLabel, plot.top - 6));
  }

  void _garisPutus(Canvas canvas, Offset awal, Offset akhir, Paint cat) {
    const panjang = 4.0;
    const jeda = 3.0;
    final total = (akhir - awal).distance;
    final arah = (akhir - awal) / total;
    var posisi = 0.0;
    while (posisi < total) {
      final selesai = (posisi + panjang).clamp(0.0, total).toDouble();
      canvas.drawLine(awal + arah * posisi, awal + arah * selesai, cat);
      posisi = selesai + jeda;
    }
  }

  void _tulisLabel(Canvas canvas, String teks, Offset posisi) {
    _buatLabel(teks).paint(canvas, posisi);
  }

  TextPainter _buatLabel(String teks) {
    return TextPainter(
      text: TextSpan(
        text: teks,
        style: const TextStyle(
          fontSize: 10,
          color: AppColors.inkMuted,
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(covariant _PelukisGrafik oldDelegate) {
    return oldDelegate.nilai != nilai ||
        oldDelegate.maks != maks ||
        oldDelegate.seri != seri;
  }
}
