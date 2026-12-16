import 'package:flutter/material.dart';

import '../logic/diagnosa.dart';
import '../theme/app_theme.dart';
import 'status_chip.dart';

Future<void> tampilkanTentangMetode(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tentang metode',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Aplikasi ini mengikuti alur sistem pakar pada notebook sumber: '
                '21 penyakit, 43 gejala, dan 21 aturan IF-THEN. Tiga metode '
                'bekerja berurutan untuk menghasilkan peringkat diagnosis.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: 20),
              const _Metode(
                nomor: '1',
                judul: 'Backward Chaining',
                isi:
                    'Setiap penyakit dijadikan goal. Sistem menelusuri aturan '
                    'IF-THEN penyakit tersebut dan memeriksa apakah semua '
                    'gejalanya dialami. Penyakit berstatus Terbukti bila '
                    'seluruh gejala pada aturannya dipilih.',
              ),
              const _Metode(
                nomor: '2',
                judul: 'BWM (Best-Worst Method)',
                isi:
                    'Gejala pada setiap penyakit diberi bobot melalui '
                    'perbandingan gejala terbaik dan terburuk. Bobot yang '
                    'dipakai di aplikasi berasal dari perhitungan pakar pada '
                    'notebook dan sudah konsisten (CR <= 0,1).',
              ),
              const _Metode(
                nomor: '3',
                judul: 'Fuzzy Tsukamoto',
                isi:
                    'Dua input diolah dengan 9 aturan fuzzy monotonik: X '
                    '(rasio gejala cocok) dan W (jumlah bobot BWM gejala yang '
                    'cocok). Defuzzifikasi rata-rata terbobot menghasilkan '
                    'derajat keyakinan Z dari 0 sampai 100 persen.',
              ),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Arti status',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              const _ArtiStatus(
                status: StatusDiagnosa.terbukti,
                keterangan: 'Semua gejala pada aturan penyakit terpenuhi.',
              ),
              const SizedBox(height: 8),
              const _ArtiStatus(
                status: StatusDiagnosa.kemungkinan,
                keterangan: 'Derajat keyakinan Z minimal 50 persen.',
              ),
              const SizedBox(height: 8),
              const _ArtiStatus(
                status: StatusDiagnosa.kurangMungkin,
                keterangan:
                    'Derajat keyakinan Z di atas 0 dan di bawah 50 persen.',
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.info_outline,
                        size: 18,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Hasil aplikasi hanya untuk pembelajaran dan skrining '
                        'awal, bukan pengganti pemeriksaan dokter gigi.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Metode extends StatelessWidget {
  const _Metode({required this.nomor, required this.judul, required this.isi});

  final String nomor;
  final String judul;
  final String isi;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.tealTint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              nomor,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.tealDeep,
                fontFeatures: tabularFigures,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(isi, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtiStatus extends StatelessWidget {
  const _ArtiStatus({required this.status, required this.keterangan});

  final StatusDiagnosa status;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        StatusChip(status: status),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            keterangan,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}
