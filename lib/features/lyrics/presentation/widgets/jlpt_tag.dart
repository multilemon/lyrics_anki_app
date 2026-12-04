import 'package:flutter/material.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/result_card.dart';

class JlptTag extends StatelessWidget {
  const JlptTag({
    required this.level,
    required this.color,
    super.key,
  });

  final String level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final trimmed = level.trim();
    if (trimmed.isNotEmpty) {
      return Tag(label: trimmed, color: color);
    }
    return const Tag(label: 'Other', color: AppColors.textTertiary);
  }
}
