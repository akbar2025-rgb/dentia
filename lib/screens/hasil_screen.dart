import 'package:flutter/material.dart';

import '../logic/diagnosa.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/anatomy_highlight.dart';
import '../widgets/bar_skor.dart';
import '../widgets/status_chip.dart';
import 'detail_screen.dart';

class HasilScreen extends StatelessWidget {
  const HasilScreen({
    super.key,
    required this.hasil,
    required this.jumlahGejala,
  });

  final List<HasilDiagnosa> hasil;
  final int jumlahGejala;

  void _bukaDetail(BuildContext context, HasilDiagnosa item) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => DetailScreen(hasil: item)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil diagnosis')),
      body: hasil.isEmpty
          ? _HasilKosong(onKembali: () => Navigator.of(context).pop())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
              children: [
                Text(
                  'Berdasarkan $jumlahGejala gejala yang dipilih.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 16),
                _KartuUtama(
                  hasil: hasil.first,
                  onDetail: () => _bukaDetail(context, hasil.first),
                ),
                if (hasil.length > 1) ...[
                  const SizedBox(height: 30),
                  Text('Peringkat lainnya', style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Diurutkan menurut status, lalu derajat keyakinan fuzzy.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  _KartuPeringkat(
                    daftar: hasil.skip(1).toList(growable: false),
                    onTap: (item) => _bukaDetail(context, item),
                  ),
                ],
                const SizedBox(height: 24),
                const _CatatanMetode(),
                const SizedBox(height: 14),
                const _Peringatan(),
              ],
            ),
    );
  }
}

class _KartuUtama extends StatelessWidget {
  const _KartuUtama({required this.hasil, required this.onDetail});

  final HasilDiagnosa hasil;
  final VoidCallback onDetail;

  Color get _warnaHeader => switch (hasil.status) {
    StatusDiagnosa.terbukti => AppColors.tealSoft,
    StatusDiagnosa.kemungkinan => AppColors.amberSoft,
    StatusDiagnosa.kurangMungkin => AppColors.surfaceMuted,
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final penyakit = hasil.penyakit;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                color: _warnaHeader,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusChip(status: hasil.status),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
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
                    const SizedBox(height: 16),
                    Text(penyakit.nama, style: textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(penyakit.kategori, style: textTheme.bodySmall),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          persen(hasil.keyakinan),
                          key: const Key('keyakinan-utama'),
                          style: textTheme.displaySmall?.copyWith(
                            fontSize: 40,
                            letterSpacing: -1.1,
                            color: hasil.status.warna,
                            fontFeatures: tabularFigures,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              'keyakinan fuzzy',
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    BarSkor(
                      nilai: hasil.keyakinan / 100,
                      warna: hasil.status.warna,
                      warnaLatar: AppColors.surface,
                      tinggi: 8,
                      labelSemantik:
                          'Derajat keyakinan ${persen(hasil.keyakinan)}',
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${hasil.jumlahCocok} dari ${hasil.jumlahPremis} gejala '
                      'pada aturan cocok',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.ink,
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tentang penyakit', style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(penyakit.deskripsi, style: textTheme.bodyMedium),
                    const SizedBox(height: 20),
                    Text('Visualisasi anatomi', style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Model 3D interaktif menunjukkan area yang terkena penyakit.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    AnatomyHighlight(areas: penyakit.area),
                    const SizedBox(height: 20),
                    Text('Penanganan awal', style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(penyakit.solusi, style: textTheme.bodyMedium),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('detail-utama'),
                        onPressed: onDetail,
                        icon: const Icon(Icons.calculate_outlined, size: 20),
                        label: const Text('Lihat perhitungan'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuPeringkat extends StatelessWidget {
  const _KartuPeringkat({required this.daftar, required this.onTap});

  final List<HasilDiagnosa> daftar;
  final void Function(HasilDiagnosa item) onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < daftar.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            InkWell(
              key: Key('hasil-item-${daftar[i].penyakit.kode}'),
              onTap: () => onTap(daftar[i]),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${i + 2}',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.inkMuted,
                              fontFeatures: tabularFigures,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                daftar[i].penyakit.nama,
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusChip(status: daftar[i].status),
                                  Text(
                                    '${daftar[i].jumlahCocok}/'
                                    '${daftar[i].jumlahPremis} gejala cocok',
                                    style: textTheme.bodySmall?.copyWith(
                                      fontFeatures: tabularFigures,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              persen(daftar[i].keyakinan),
                              style: textTheme.titleMedium?.copyWith(
                                color: daftar[i].status.warna,
                                fontFeatures: tabularFigures,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: AppColors.inkMuted,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(left: 38),
                      child: BarSkor(
                        nilai: daftar[i].keyakinan / 100,
                        warna: daftar[i].status.warna,
                        tinggi: 6,
                        labelSemantik:
                            'Keyakinan ${persen(daftar[i].keyakinan)}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CatatanMetode extends StatelessWidget {
  const _CatatanMetode();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.tealSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cara skor dihitung', style: textTheme.titleSmall),
          const SizedBox(height: 6),
          Text(
            'X adalah rasio gejala cocok dan W adalah jumlah bobot BWM gejala '
            'yang cocok. Keduanya diolah dengan Fuzzy Tsukamoto menjadi '
            'keyakinan Z. Status Terbukti diberikan bila semua gejala pada '
            'aturan terpenuhi.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.ink),
          ),
        ],
      ),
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
              'Hasil ini hanya skrining awal. Jika keluhan berlanjut, '
              'periksakan diri ke dokter gigi.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _HasilKosong extends StatelessWidget {
  const _HasilKosong({required this.onKembali});

  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.search_off,
                size: 32,
                color: AppColors.inkMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada penyakit yang cocok',
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Coba pilih gejala lain yang lebih spesifik, lalu jalankan '
              'diagnosa kembali.',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('ubah-pilihan'),
              onPressed: onKembali,
              child: const Text('Ubah pilihan gejala'),
            ),
          ],
        ),
      ),
    );
  }
}
