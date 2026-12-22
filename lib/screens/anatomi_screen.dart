import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/sketchfab_embed.dart';

class AnatomiScreen extends StatefulWidget {
  const AnatomiScreen({super.key});

  @override
  State<AnatomiScreen> createState() => _AnatomiScreenState();
}

class _AnatomiScreenState extends State<AnatomiScreen> {
  int _kunciViewer = 0;

  void _aturUlang() {
    setState(() => _kunciViewer++);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Anatomi gigi')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(
                  'Seret untuk memutar, cubit untuk memperbesar. Model 3D '
                  '"Mouth" oleh TaddyModels di Sketchfab (online).',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 16),
                _panggung(),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.swipe,
                        size: 18,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Seret untuk memutar dan cubit untuk memperbesar '
                        'di dalam pemutar Sketchfab.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: SizedBox.shrink()),
                    IconButton.outlined(
                      key: const Key('reset-tampilan'),
                      tooltip: 'Atur ulang tampilan',
                      onPressed: _aturUlang,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.restart_alt),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _CatatanModel(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _panggung() {
    return Semantics(
      label: 'Model anatomi gigi tiga dimensi',
      hint: 'Seret untuk memutar, cubit untuk memperbesar.',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380, maxHeight: 380),
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.divider),
              ),
              clipBehavior: Clip.antiAlias,
              child: SketchfabEmbed(
                key: ValueKey('viewer-sketchfab-$_kunciViewer'),
                fallback: const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CatatanModel extends StatelessWidget {
  const _CatatanModel();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tentang model', style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Model "Mouth" oleh TaddyModels (Sketchfab) ditampilkan '
                  'secara online melalui embed resmi dan membutuhkan '
                  'internet. Tanpa internet, model tidak dapat dimuat; '
                  'ketuk Coba lagi setelah internet tersedia.',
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
