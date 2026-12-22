import 'package:flutter/material.dart';

import '../data/basis_pengetahuan.dart';
import '../logic/diagnosa.dart';
import '../models/kelompok_gejala.dart';
import '../theme/app_theme.dart';
import '../widgets/tentang_metode.dart';
import 'anatomi_screen.dart';
import 'hasil_screen.dart';

class KonsultasiScreen extends StatefulWidget {
  const KonsultasiScreen({super.key});

  @override
  State<KonsultasiScreen> createState() => _KonsultasiScreenState();
}

class _KonsultasiScreenState extends State<KonsultasiScreen> {
  final Set<String> _dipilih = <String>{};
  final TextEditingController _pencarian = TextEditingController();
  String _kueri = '';

  @override
  void dispose() {
    _pencarian.dispose();
    super.dispose();
  }

  bool _cocok(String kode) {
    if (_kueri.isEmpty) return true;
    final teks = '$kode ${gejala[kode]}'.toLowerCase();
    return teks.contains(_kueri);
  }

  void _ubahPencarian(String nilai) {
    setState(() => _kueri = nilai.trim().toLowerCase());
  }

  void _hapusPencarian() {
    _pencarian.clear();
    _ubahPencarian('');
  }

  void _bukaAnatomi() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AnatomiScreen()));
  }

  void _toggle(String kode) {
    setState(() {
      if (!_dipilih.add(kode)) {
        _dipilih.remove(kode);
      }
    });
  }

  void _reset() {
    setState(() {
      _dipilih.clear();
      _pencarian.clear();
      _kueri = '';
    });
  }

  void _diagnosa() {
    if (_dipilih.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HasilScreen(
          hasil: jalankanDiagnosa(_dipilih),
          jumlahGejala: _dipilih.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarKelompok = [
      for (final kelompok in kelompokGejala)
        if (kelompok.kode.any(_cocok)) kelompok,
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(onTentang: () => tampilkanTentangMetode(context)),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: _KartuAnatomi(onTap: _bukaAnatomi),
              ),
            ),
            PinnedHeaderSliver(
              child: ColoredBox(
                color: AppColors.cream,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: TextField(
                    key: const Key('cari-gejala'),
                    controller: _pencarian,
                    onChanged: _ubahPencarian,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Cari gejala atau kode, misalnya G12',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _kueri.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: _hapusPencarian,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            if (daftarKelompok.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _PencarianKosong(
                  kueri: _pencarian.text,
                  onHapus: _hapusPencarian,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                sliver: SliverList.list(
                  children: [
                    for (final kelompok in daftarKelompok) ...[
                      _KartuKelompok(
                        kelompok: kelompok,
                        terpilih: _dipilih,
                        kodeTampil: kelompok.kode
                            .where(_cocok)
                            .toList(growable: false),
                        onToggle: _toggle,
                      ),
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 4),
                    _CatatanBasis(),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _BilahDiagnosa(
        jumlah: _dipilih.length,
        onReset: _reset,
        onDiagnosa: _diagnosa,
      ),
    );
  }
}

class _KartuAnatomi extends StatelessWidget {
  const _KartuAnatomi({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Buka model anatomi gigi',
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('buka-anatomi'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.threed_rotation,
                    size: 23,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Anatomi gigi', style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        'Putar 360° dan buka mulut dengan ketukan.',
                        style: textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.inkMuted,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onTentang});

  final VoidCallback onTentang;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Sistem Pakar '),
                TextSpan(
                  text: 'Gigi',
                  style: TextStyle(color: AppColors.teal),
                ),
              ],
            ),
            style: textTheme.displaySmall,
          ),
          const SizedBox(height: 10),
          Text(
            'Kenali kemungkinan penyakit gigi dan mulut dari gejala yang Anda '
            'alami. Pilih gejala yang dirasakan, lalu jalankan diagnosa.',
            style: textTheme.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Backward Chaining · BWM · Fuzzy Tsukamoto',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextButton.icon(
                  onPressed: onTentang,
                  icon: const Icon(Icons.info_outline, size: 17),
                  label: const Text('Tentang metode'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuKelompok extends StatelessWidget {
  const _KartuKelompok({
    required this.kelompok,
    required this.terpilih,
    required this.kodeTampil,
    required this.onToggle,
  });

  final KelompokGejala kelompok;
  final Set<String> terpilih;
  final List<String> kodeTampil;
  final void Function(String kode) onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final jumlahDipilih = kodeTampil.where(terpilih.contains).length;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(kelompok.nama, style: textTheme.titleMedium),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: jumlahDipilih > 0
                        ? AppColors.tealTint
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    jumlahDipilih > 0
                        ? '$jumlahDipilih/${kodeTampil.length} dipilih'
                        : '${kodeTampil.length} gejala',
                    style: textTheme.labelSmall?.copyWith(
                      color: jumlahDipilih > 0
                          ? AppColors.tealDeep
                          : AppColors.inkMuted,
                      fontWeight: FontWeight.w600,
                      fontFeatures: tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          for (var i = 0; i < kodeTampil.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            _GejalaTile(
              kode: kodeTampil[i],
              dipilih: terpilih.contains(kodeTampil[i]),
              onToggle: () => onToggle(kodeTampil[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _GejalaTile extends StatelessWidget {
  const _GejalaTile({
    required this.kode,
    required this.dipilih,
    required this.onToggle,
  });

  final String kode;
  final bool dipilih;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      checked: dipilih,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        color: dipilih ? AppColors.tealSoft : Colors.transparent,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: Key('gejala-$kode'),
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: dipilih ? AppColors.teal : AppColors.surface,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: dipilih ? AppColors.teal : AppColors.outline,
                          width: 1.6,
                        ),
                      ),
                      child: dipilih
                          ? const Icon(
                              Icons.check,
                              size: 15,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    constraints: const BoxConstraints(minWidth: 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dipilih
                          ? AppColors.tealTint
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      kode,
                      style: textTheme.labelSmall?.copyWith(
                        color: dipilih
                            ? AppColors.tealDeep
                            : AppColors.inkMuted,
                        fontWeight: FontWeight.w600,
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      gejala[kode]!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: dipilih ? AppColors.tealDeep : AppColors.ink,
                        fontWeight: dipilih ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PencarianKosong extends StatelessWidget {
  const _PencarianKosong({required this.kueri, required this.onHapus});

  final String kueri;
  final VoidCallback onHapus;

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
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.search_off,
                size: 30,
                color: AppColors.inkMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Gejala tidak ditemukan',
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Tidak ada gejala yang cocok dengan "$kueri". Coba kata kunci '
              'lain atau kode gejala.',
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onHapus,
              child: const Text('Hapus pencarian'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatatanBasis extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
              size: 17,
              color: AppColors.inkMuted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Basis pengetahuan: ${gejala.length} gejala, '
                  '${penyakit.length} penyakit, ${basisAturan.length} aturan.',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hasil aplikasi hanya skrining awal, bukan pengganti '
                  'pemeriksaan dokter gigi.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BilahDiagnosa extends StatelessWidget {
  const _BilahDiagnosa({
    required this.jumlah,
    required this.onReset,
    required this.onDiagnosa,
  });

  final int jumlah;
  final VoidCallback onReset;
  final VoidCallback onDiagnosa;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final ringkas = constraints.maxWidth < 300;
              final info = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$jumlah gejala dipilih',
                    style: textTheme.titleSmall?.copyWith(
                      fontFeatures: tabularFigures,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (jumlah > 0) ...[
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: const BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          jumlah == 0
                              ? 'Pilih minimal satu gejala'
                              : 'Siap dihitung',
                          style: textTheme.bodySmall?.copyWith(
                            color: jumlah > 0
                                ? AppColors.tealDeep
                                : AppColors.inkMuted,
                            fontWeight: jumlah > 0
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              );
              final tombolDiagnosa = FilledButton(
                key: const Key('diagnosa-button'),
                onPressed: jumlah == 0 ? null : onDiagnosa,
                child: const Text('Diagnosa'),
              );

              if (ringkas) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: info),
                        if (jumlah > 0)
                          TextButton(
                            key: const Key('reset-pilihan'),
                            onPressed: onReset,
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    tombolDiagnosa,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: info),
                  if (jumlah > 0)
                    TextButton(
                      key: const Key('reset-pilihan'),
                      onPressed: onReset,
                      child: const Text('Reset'),
                    ),
                  const SizedBox(width: 4),
                  tombolDiagnosa,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
