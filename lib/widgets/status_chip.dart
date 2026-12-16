import 'package:flutter/material.dart';

import '../logic/diagnosa.dart';
import '../theme/app_theme.dart';

extension StatusDiagnosaStyle on StatusDiagnosa {
  Color get warna => switch (this) {
    StatusDiagnosa.terbukti => AppColors.teal,
    StatusDiagnosa.kemungkinan => AppColors.amber,
    StatusDiagnosa.kurangMungkin => AppColors.neutral,
  };

  Color get warnaLatar => switch (this) {
    StatusDiagnosa.terbukti => AppColors.tealTint,
    StatusDiagnosa.kemungkinan => AppColors.amberTint,
    StatusDiagnosa.kurangMungkin => AppColors.neutralTint,
  };

  IconData get ikon => switch (this) {
    StatusDiagnosa.terbukti => Icons.check_circle_outline,
    StatusDiagnosa.kemungkinan => Icons.help_outline,
    StatusDiagnosa.kurangMungkin => Icons.info_outline,
  };
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StatusDiagnosa status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: status.warnaLatar,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: status.warna.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.ikon, size: 15, color: status.warna),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              status.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: status.warna, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
