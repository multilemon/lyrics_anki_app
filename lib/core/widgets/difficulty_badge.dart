import 'package:flutter/material.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';

extension SongDifficultyUi on SongDifficulty {
  String get label => switch (this) {
    SongDifficulty.beginner => 'Beginner',
    SongDifficulty.intermediate => 'Intermediate',
    SongDifficulty.advanced => 'Advanced',
  };

  Color get color => switch (this) {
    SongDifficulty.beginner => AppColors.success,
    SongDifficulty.intermediate => AppColors.sakura,
    SongDifficulty.advanced => AppColors.accent,
  };

  IconData get icon => switch (this) {
    SongDifficulty.beginner => Icons.spa_rounded,
    SongDifficulty.intermediate => Icons.local_fire_department_rounded,
    SongDifficulty.advanced => Icons.auto_awesome_rounded,
  };
}

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({
    required this.difficulty,
    this.compact = false,
    super.key,
  });

  final SongDifficulty difficulty;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = difficulty.color;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(compact ? 10 : 12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            difficulty.icon,
            size: compact ? 12 : 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            difficulty.label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 10 : 11,
            ),
          ),
        ],
      ),
    );
  }
}
