import 'package:flutter/material.dart';

import '../data/basis_pengetahuan.dart';
import '../data/bobot_bwm.dart';
import '../logic/diagnosa.dart';
import '../logic/fuzzy_tsukamoto.dart';
import '../models/bobot_bwm.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/bar_skor.dart';
import '../widgets/grafik_fuzzy.dart';
import '../widgets/status_chip.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.hasil});

  final HasilDiagnosa hasil;

  @override
  Widget build(BuildContext context) {
    final penyakit = hasil.penyakit;
    final bwm = bobotBwm[penyakit.kode]!;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail perhitungan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Ringkasan(hasil: hasil),
          const SizedBox(height: 24),
          _Seksi(
            judul: 'Tentang penyakit',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  penyakit.deskripsi,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  'Penanganan awal',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  penyakit.solusi,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 10),
                _BarisInfo(label: 'Kategori', nilai: penyakit.kategori),
                _BarisInfo(label: 'ICD-10', nilai: penyakit.icd10),
                _BarisInfo(label: 'ICD-11', nilai: penyakit.icd11),
              ],
            ),
          ),
          _Seksi(
            judul: 'Aturan ${hasil.aturan.id}',
            keterangan:
                'Backward chaining memeriksa setiap gejala pada aturan '
                'penyakit ini. Semua gejala harus dialami agar status '
                'Terbukti.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hasil.aturan.teksIfThen,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < hasil.aturan.premis.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _BarisGejala(
                    kode: hasil.aturan.premis[i],
                    dialami: hasil.gejalaCocok.contains(hasil.aturan.premis[i]),
                    bobot: bwm.bobotGejala(hasil.aturan.premis[i]),
                  ),
                ],
              ],
            ),
          ),
          _Seksi(
            judul: 'Fuzzy Tsukamoto',
            keterangan:
                'Dua input fuzzy dihitung dari gejala yang cocok, lalu '
                'didefuzzifikasi menjadi derajat keyakinan.',
            child: _IsiFuzzy(hasil: hasil),
          ),
          _Seksi(
            judul: 'BWM (Best-Worst Method)',
            keterangan:
                'Bobot gejala berasal dari model BWM pada notebook sumber. '
                'CR di bawah atau sama dengan 0,1 berarti konsisten.',
            child: _IsiBwm(bwm: bwm),
          ),
          const _Peringatan(),
        ],
      ),
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.hasil});

  final HasilDiagnosa hasil;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final penyakit = hasil.penyakit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusChip(status: hasil.status),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.divider),
              ),
              child: Text(
                penyakit.kode,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w600,
                  fontFeatures: tabularFigures,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(penyakit.nama, style: textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          penyakit.kategori,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              persen(hasil.keyakinan),
              style: textTheme.displaySmall?.copyWith(
                fontSize: 36,
                letterSpacing: -1,
                color: hasil.status.warna,
                fontFeatures: tabularFigures,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text('keyakinan fuzzy', style: textTheme.bodySmall),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        BarSkor(
          nilai: hasil.keyakinan / 100,
          warna: hasil.status.warna,
          tinggi: 8,
          labelSemantik: 'Derajat keyakinan ${persen(hasil.keyakinan)}',
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _MetrikRingkas(
                label: 'Cocok',
                nilai: '${hasil.jumlahCocok}/${hasil.jumlahPremis}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MetrikRingkas(
                label: 'Rasio X',
                nilai: angkaDesimal(hasil.rasioCocok, desimal: 2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MetrikRingkas(
                label: 'Bobot W',
                nilai: angkaDesimal(hasil.skorBwm, desimal: 3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetrikRingkas extends StatelessWidget {
  const _MetrikRingkas({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall,
          ),
          const SizedBox(height: 2),
          Text(
            nilai,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium?.copyWith(
              fontFeatures: tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _Seksi extends StatelessWidget {
  const _Seksi({required this.judul, this.keterangan, required this.child});

  final String judul;
  final String? keterangan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: textTheme.titleLarge),
          if (keterangan != null) ...[
            const SizedBox(height: 4),
            Text(keterangan!, style: textTheme.bodySmall),
          ],
          const SizedBox(height: 10),
          Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.divider),
            ),
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ],
      ),
    );
  }
}

class _BarisInfo extends StatelessWidget {
  const _BarisInfo({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 84, child: Text(label, style: textTheme.bodySmall)),
          Expanded(child: Text(nilai, style: textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _BarisGejala extends StatelessWidget {
  const _BarisGejala({
    required this.kode,
    required this.dialami,
    required this.bobot,
  });

  final String kode;
  final bool dialami;
  final double bobot;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: dialami
            ? AppColors.tealSoft
            : AppColors.cream.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              dialami
                  ? Icons.check_circle_outline
                  : Icons.remove_circle_outline,
              size: 18,
              color: dialami ? AppColors.teal : AppColors.inkMuted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$kode · ${gejala[kode]}', style: textTheme.bodyMedium),
                Text(
                  dialami ? 'Dialami' : 'Tidak dialami',
                  style: textTheme.bodySmall?.copyWith(
                    color: dialami ? AppColors.tealDeep : AppColors.inkMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            angkaDesimal(bobot, desimal: 3),
            style: textTheme.labelMedium?.copyWith(
              fontFeatures: tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _IsiFuzzy extends StatelessWidget {
  const _IsiFuzzy({required this.hasil});

  final HasilDiagnosa hasil;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final seriX = [
      SeriFuzzy(label: 'Sedikit', warna: AppColors.neutral, fungsi: muXSedikit),
      SeriFuzzy(
        label: 'Sedang',
        warna: AppColors.terracotta,
        fungsi: muXSedang,
      ),
      SeriFuzzy(label: 'Banyak', warna: AppColors.teal, fungsi: muXBanyak),
    ];
    final seriW = [
      SeriFuzzy(label: 'Rendah', warna: AppColors.neutral, fungsi: muWRendah),
      SeriFuzzy(
        label: 'Sedang',
        warna: AppColors.terracotta,
        fungsi: muWSedang,
      ),
      SeriFuzzy(label: 'Tinggi', warna: AppColors.teal, fungsi: muWTinggi),
    ];
    final seriZ = [
      SeriFuzzy(label: 'Kecil', warna: AppColors.neutral, fungsi: muZKecil),
      SeriFuzzy(
        label: 'Sedang',
        warna: AppColors.terracotta,
        fungsi: muZSedang,
      ),
      SeriFuzzy(label: 'Besar', warna: AppColors.teal, fungsi: muZBesar),
    ];

    final totalAlfa = hasil.fuzzy.aktif.fold<double>(
      0,
      (jumlah, a) => jumlah + a.alfa,
    );
    final totalAlfaZ = hasil.fuzzy.aktif.fold<double>(
      0,
      (jumlah, a) => jumlah + a.alfa * a.z,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _InputFuzzy(
          label: 'X · rasio gejala cocok',
          nilai: hasil.rasioCocok,
          teksNilai: angkaDesimal(hasil.rasioCocok, desimal: 2),
          warna: AppColors.teal,
          keterangan: '${hasil.jumlahCocok} dari ${hasil.jumlahPremis} gejala',
        ),
        const SizedBox(height: 14),
        _InputFuzzy(
          label: 'W · skor BWM terbobot',
          nilai: hasil.skorBwm,
          teksNilai: angkaDesimal(hasil.skorBwm, desimal: 3),
          warna: AppColors.terracotta,
          keterangan: 'Jumlah bobot gejala yang cocok',
        ),
        const SizedBox(height: 20),
        _TabelFuzzifikasi(
          judul: 'Derajat keanggotaan X',
          nilai: fuzzifikasiX(hasil.rasioCocok),
        ),
        const SizedBox(height: 14),
        _TabelFuzzifikasi(
          judul: 'Derajat keanggotaan W',
          nilai: fuzzifikasiW(hasil.skorBwm),
        ),
        const SizedBox(height: 22),
        GrafikKeanggotaan(
          judul: 'Fungsi keanggotaan X',
          nilai: hasil.rasioCocok,
          maks: 1,
          seri: seriX,
        ),
        const SizedBox(height: 20),
        GrafikKeanggotaan(
          judul: 'Fungsi keanggotaan W',
          nilai: hasil.skorBwm,
          maks: 1,
          seri: seriW,
        ),
        const SizedBox(height: 20),
        GrafikKeanggotaan(
          judul: 'Fungsi keanggotaan Z',
          nilai: hasil.keyakinan,
          maks: 100,
          seri: seriZ,
        ),
        const SizedBox(height: 22),
        Text('Rule fuzzy yang menyala', style: textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Hanya rule dengan nilai alfa di atas 0 yang ditampilkan.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        if (hasil.fuzzy.aktif.isEmpty)
          Text('Tidak ada rule fuzzy yang menyala.', style: textTheme.bodySmall)
        else
          for (var i = 0; i < hasil.fuzzy.aktif.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'X ${hasil.fuzzy.aktif[i].aturan.x} dan W '
                    '${hasil.fuzzy.aktif[i].aturan.w} → Z '
                    '${hasil.fuzzy.aktif[i].aturan.z}',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'alfa ${angkaDesimal(hasil.fuzzy.aktif[i].alfa, desimal: 3)}'
                    ' · z ${angkaDesimal(hasil.fuzzy.aktif[i].z, desimal: 2)}',
                    style: textTheme.bodySmall?.copyWith(
                      fontFeatures: tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
          ],
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.tealSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Defuzzifikasi', style: textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                'Z = Σ(alfa × z) / Σ(alfa)',
                style: textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
              ),
              const SizedBox(height: 4),
              Text(
                'Z = ${angkaDesimal(totalAlfaZ, desimal: 2)} / '
                '${angkaDesimal(totalAlfa, desimal: 3)} = '
                '${persen(hasil.keyakinan, desimal: 2)}',
                key: const Key('defuzzifikasi'),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.tealDeep,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InputFuzzy extends StatelessWidget {
  const _InputFuzzy({
    required this.label,
    required this.nilai,
    required this.teksNilai,
    required this.warna,
    required this.keterangan,
  });

  final String label;
  final double nilai;
  final String teksNilai;
  final Color warna;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: textTheme.titleSmall)),
            Text(
              teksNilai,
              style: textTheme.labelMedium?.copyWith(
                color: warna,
                fontFeatures: tabularFigures,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        BarSkor(
          nilai: nilai,
          warna: warna,
          tinggi: 7,
          labelSemantik: '$label $teksNilai',
        ),
        const SizedBox(height: 4),
        Text(keterangan, style: textTheme.bodySmall),
      ],
    );
  }
}

class _TabelFuzzifikasi extends StatelessWidget {
  const _TabelFuzzifikasi({required this.judul, required this.nilai});

  final String judul;
  final Map<String, double> nilai;

  Color _warna(String himpunan) {
    return switch (himpunan) {
      'Sedang' => AppColors.terracotta,
      'Banyak' || 'Tinggi' || 'Besar' => AppColors.teal,
      _ => AppColors.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(judul, style: textTheme.titleSmall),
        const SizedBox(height: 6),
        for (final entry in nilai.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 68,
                  child: Text(
                    entry.key,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Expanded(
                  child: BarSkor(
                    nilai: entry.value,
                    warna: _warna(entry.key),
                    tinggi: 6,
                    labelSemantik:
                        '${entry.key} ${angkaDesimal(entry.value, desimal: 3)}',
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 44,
                  child: Text(
                    angkaDesimal(entry.value, desimal: 3),
                    textAlign: TextAlign.right,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.ink,
                      fontFeatures: tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _IsiBwm extends StatelessWidget {
  const _IsiBwm({required this.bwm});

  final BobotBwm bwm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Best: ${bwm.best} · ${gejala[bwm.best]}',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Worst: ${bwm.worst} · ${gejala[bwm.worst]}',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Bobot gejala', style: textTheme.titleSmall),
        const SizedBox(height: 4),
        for (final entry in bwm.bobot.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${entry.key} · ${gejala[entry.key]}',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      angkaDesimal(entry.value, desimal: 3),
                      style: textTheme.labelMedium?.copyWith(
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: BarSkor(
                        nilai: entry.value,
                        warna: AppColors.teal,
                        tinggi: 6,
                        labelSemantik:
                            'Bobot ${entry.key} '
                            '${angkaDesimal(entry.value, desimal: 3)}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'BO ${angkaDesimal(bwm.bo[entry.key] ?? 0, desimal: 0)}'
                      ' · OW '
                      '${angkaDesimal(bwm.ow[entry.key] ?? 0, desimal: 0)}',
                      style: textTheme.bodySmall?.copyWith(
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        const Divider(),
        const SizedBox(height: 10),
        Text(
          'a_BW ${angkaDesimal(bwm.aBw, desimal: 0)} · '
          'xi* ${angkaDesimal(bwm.xi, desimal: 4)} · '
          'CI ${angkaDesimal(bwm.ci, desimal: 2)} · '
          'CR ${angkaDesimal(bwm.cr, desimal: 4)}',
          style: textTheme.bodySmall?.copyWith(fontFeatures: tabularFigures),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(
              bwm.konsisten ? Icons.check_circle_outline : Icons.error_outline,
              size: 16,
              color: bwm.konsisten ? AppColors.teal : AppColors.danger,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                bwm.konsisten
                    ? 'Konsisten (CR ≤ 0,1)'
                    : 'Tidak konsisten (CR > 0,1)',
                style: textTheme.bodySmall?.copyWith(
                  color: bwm.konsisten ? AppColors.tealDeep : AppColors.danger,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Peringatan extends StatelessWidget {
  const _Peringatan();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_outline,
              size: 18,
              color: AppColors.inkMuted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Hasil ini hanya skrining awal, bukan pengganti pemeriksaan dokter '
              'gigi. Detail perhitungan mengikuti notebook sumber.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
