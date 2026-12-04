import 'package:flutter/material.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';

const Map<String, Color> kJlptColors = {
  'N5': Color(0xFF4CAF50),
  'N4': Color(0xFF009688),
  'N3': Color(0xFFFFB300),
  'N2': Color(0xFFFF7043),
  'N1': Color(0xFFE06060),
};

class JlptDistributionBar extends StatefulWidget {
  const JlptDistributionBar({
    required this.distribution,
    this.height = 10,
    super.key,
  });

  final Map<String, int> distribution;
  final double height;

  @override
  State<JlptDistributionBar> createState() => _JlptDistributionBarState();
}

class _JlptDistributionBarState extends State<JlptDistributionBar> {
  bool _animated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _animated = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.distribution.values.fold(0, (s, v) => s + v);
    if (total == 0) return const SizedBox.shrink();

    final segments = [
      for (final level in kJlptLevels)
        if ((widget.distribution[level] ?? 0) > 0)
          _BarSegment(
            level: level,
            fraction: (widget.distribution[level] ?? 0) / total,
            color: kJlptColors[level] ?? AppColors.textTertiary,
          ),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.height / 2),
      child: SizedBox(
        height: widget.height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            return Row(
              children: [
                for (final seg in segments)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    width: _animated ? maxWidth * seg.fraction : 0,
                    height: widget.height,
                    color: seg.color,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BarSegment {
  const _BarSegment({
    required this.level,
    required this.fraction,
    required this.color,
  });

  final String level;
  final double fraction;
  final Color color;
}

class JlptDistributionLegend extends StatelessWidget {
  const JlptDistributionLegend({
    required this.distribution,
    this.showPercentage = false,
    super.key,
  });

  final Map<String, int> distribution;
  final bool showPercentage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = distribution.values.fold(0, (s, v) => s + v);
    if (total == 0) return const SizedBox.shrink();

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final level in kJlptLevels)
          if ((distribution[level] ?? 0) > 0)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: kJlptColors[level] ?? AppColors.textTertiary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  showPercentage
                      ? '$level '
                            '${((distribution[level]! / total) * 100).round()}%'
                      : '$level: ${distribution[level]}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
      ],
    );
  }
}
