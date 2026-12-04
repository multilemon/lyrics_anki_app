import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyrics_anki_app/core/theme/app_colors.dart';
import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';
import 'package:lyrics_anki_app/features/lyrics/presentation/widgets/staggered_list_item.dart';
import 'package:lyrics_anki_app/features/settings/presentation/providers/jlpt_level_notifier.dart';

class FilteredStudyList<T> extends ConsumerStatefulWidget {
  const FilteredStudyList({
    required this.items,
    required this.isLoading,
    required this.emptyText,
    required this.levelExtractor,
    required this.itemBuilder,
    super.key,
  });

  final List<T> items;
  final bool isLoading;
  final String emptyText;
  final String Function(T item) levelExtractor;
  final Widget Function(BuildContext context, T item, int originalIndex)
  itemBuilder;

  @override
  ConsumerState<FilteredStudyList<T>> createState() =>
      _FilteredStudyListState<T>();
}

class _FilteredStudyListState<T> extends ConsumerState<FilteredStudyList<T>>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final userJlptLevel = ref.watch(jlptLevelProvider);
    final filtered = <MapEntry<int, T>>[];

    for (var i = 0; i < widget.items.length; i++) {
      final item = widget.items[i];
      if (shouldShowJlpt(widget.levelExtractor(item), userJlptLevel)) {
        filtered.add(MapEntry(i, item));
      }
    }

    if (filtered.isEmpty) {
      if (widget.isLoading) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(color: AppColors.sakura),
          ),
        );
      }
      return Center(
        child: Text(
          widget.emptyText,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88, left: 16, right: 16),
      cacheExtent: 100,
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final entry = filtered[index];
        return StaggeredListItem(
          index: index,
          child: widget.itemBuilder(context, entry.value, entry.key),
        );
      },
    );
  }
}
