import 'package:flutter/material.dart';

import '../models/penyakit.dart';
import 'biodigital_embed.dart';

class AnatomyHighlight extends StatefulWidget {
  const AnatomyHighlight({super.key, required this.areas});

  final Set<AreaAnatomi> areas;

  @override
  State<AnatomyHighlight> createState() => _AnatomyHighlightState();
}

class _AnatomyHighlightState extends State<AnatomyHighlight> {
  int _kunciEmbed = 0;

  void _reset() {
    setState(() => _kunciEmbed++);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F8FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD4DFEC)),
          ),
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 1.3,
                child: BiodigitalEmbed(
                  key: ValueKey('embed-bio-$_kunciEmbed'),
                  fallback: const SizedBox.shrink(),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                  border: Border(
                    top: BorderSide(color: const Color(0xFFD4DFEC)),
                  ),
                ),
                child: _ActionButton(
                  icon: Icons.refresh,
                  label: 'Reset',
                  onTap: _reset,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Area yang terkena:',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C2A26),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final area in widget.areas)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5252).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color(0xFFFF5252).withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  _namaArea(area),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFD32F2F),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Model 3D di dalam gigi • BioDigital (embed MSD Manuals) • '
          'Butuh internet',
          style: TextStyle(
            fontSize: 11,
            color: const Color(0xFF55625D),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  String _namaArea(AreaAnatomi area) {
    return switch (area) {
      AreaAnatomi.pulpa => 'Pulpa',
      AreaAnatomi.dentin => 'Dentin',
      AreaAnatomi.email => 'Email',
      AreaAnatomi.gusi => 'Gusi',
      AreaAnatomi.periapikal => 'Area Periapikal',
      AreaAnatomi.periodontal => 'Jaringan Periodontal',
      AreaAnatomi.permukaan => 'Permukaan Gigi',
      AreaAnatomi.mukosa => 'Mukosa Mulut',
      AreaAnatomi.oklusi => 'Oklusi',
    };
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF0E5E54)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0E5E54),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
