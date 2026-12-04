import 'package:lyrics_anki_app/features/renshuu/data/datasources/renshuu_api_client.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_destination.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/entities/renshuu_profile.dart';
import 'package:lyrics_anki_app/features/renshuu/domain/exceptions/renshuu_exception.dart';

class RenshuuResponseMapper {
  const RenshuuResponseMapper();

  RenshuuProfile parseProfile(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0;
    final realName = (json['real_name'] ?? '').toString().trim();
    final adventureLevel = (json['adventure_level'] as num?)?.toInt() ?? 0;

    return RenshuuProfile(
      id: id,
      realName: realName.isEmpty ? 'Renshuu User' : realName,
      adventureLevel: adventureLevel,
      kao: json['kao']?.toString(),
      apiUsage: RenshuuApiClient.parseApiUsage(json),
    );
  }

  Map<RenshuuTermType, List<RenshuuDestination>> parseDestinations({
    required Map<String, dynamic> schedulesJson,
    required Map<String, dynamic> listsJson,
  }) {
    final grouped = <RenshuuTermType, List<RenshuuDestination>>{
      for (final type in RenshuuTermType.values) type: <RenshuuDestination>[],
    };

    final rawSchedules = schedulesJson['schedules'];
    if (rawSchedules is List) {
      for (final item in rawSchedules) {
        if (item is! Map<String, dynamic>) continue;
        final termType = parseTermType(item['booktype']?.toString());
        if (termType == null) continue;

        final id = item['id']?.toString();
        final name = item['name']?.toString();
        if (id == null || id.isEmpty || name == null || name.isEmpty) continue;

        final terms = item['terms'];
        final totalCount = terms is Map<String, dynamic>
            ? (terms['total_count'] as num?)?.toInt() ?? 0
            : 0;
        final isFrozen = (item['is_frozen'] as num?)?.toInt() == 1;

        grouped[termType]!.add(
          RenshuuDestination(
            id: id,
            name: name,
            termType: termType,
            kind: RenshuuDestinationKind.schedule,
            termCount: totalCount,
            isFrozen: isFrozen,
          ),
        );
      }
    }

    final termTypeGroups = listsJson['termtype_groups'];
    if (termTypeGroups is List) {
      for (final typeGroup in termTypeGroups) {
        if (typeGroup is! Map<String, dynamic>) continue;
        final termType = parseTermType(typeGroup['termtype']?.toString());
        if (termType == null) continue;

        final groups = typeGroup['groups'];
        if (groups is! List) continue;
        for (final group in groups) {
          if (group is! Map<String, dynamic>) continue;
          final groupTitle = group['group_title']?.toString();
          final lists = group['lists'];
          if (lists is! List) continue;

          for (final listItem in lists) {
            if (listItem is! Map<String, dynamic>) continue;
            final listId = listItem['list_id']?.toString();
            final title = listItem['title']?.toString();
            if (listId == null ||
                listId.isEmpty ||
                title == null ||
                title.isEmpty) {
              continue;
            }
            grouped[termType]!.add(
              RenshuuDestination(
                id: listId,
                name: title,
                termType: termType,
                kind: RenshuuDestinationKind.list,
                termCount: (listItem['num_terms'] as num?)?.toInt() ?? 0,
                groupTitle: groupTitle,
              ),
            );
          }
        }
      }
    }

    return grouped;
  }

  RenshuuDestination parseCreatedSchedule(
    Map<String, dynamic> json, {
    required String expectedName,
    required RenshuuTermType termType,
  }) {
    final rawSchedules = json['schedules'];
    if (rawSchedules is List && rawSchedules.isNotEmpty) {
      Map<String, dynamic>? matched;
      for (final item in rawSchedules) {
        if (item is Map<String, dynamic> &&
            item['name']?.toString() == expectedName &&
            parseTermType(item['booktype']?.toString()) == termType) {
          matched = item;
        }
      }
      matched ??= rawSchedules.last is Map<String, dynamic>
          ? rawSchedules.last as Map<String, dynamic>
          : null;

      if (matched != null && matched['id'] != null) {
        return RenshuuDestination(
          id: matched['id'].toString(),
          name: matched['name']?.toString() ?? expectedName,
          termType: termType,
          kind: RenshuuDestinationKind.schedule,
        );
      }
    }

    throw const RenshuuApiException(
      'Schedule was created, but Renshuu did not return its ID.',
    );
  }

  RenshuuTermType? parseTermType(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'vocab':
      case 'word':
        return RenshuuTermType.vocab;
      case 'kanji':
        return RenshuuTermType.kanji;
      case 'grammar':
        return RenshuuTermType.grammar;
      default:
        return null;
    }
  }

  List<Map<String, dynamic>> extractList(
    Map<String, dynamic> response,
    String key,
  ) {
    final raw = response[key];
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }
}
