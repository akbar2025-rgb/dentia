import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BarSkor extends StatelessWidget {
  const BarSkor({
    super.key,
    required this.nilai,
    required this.warna,
    this.warnaLatar = AppColors.surfaceMuted,
    this.tinggi = 8,
    this.labelSemantik,
  });

  final double nilai;
  final Color warna;
  final Color warnaLatar;
  final double tinggi;
  final String? labelSemantik;

  @override
  Widget build(BuildContext context) {
    final bagian = nilai.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: labelSemantik,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tinggi / 2),
        child: SizedBox(
          height: tinggi,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: bagian),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, nilaiAnim, _) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final lebar = constraints.maxWidth * nilaiAnim;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: warnaLatar),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: lebar,
                          height: tinggi,
                          child: ColoredBox(color: warna),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
