import 'package:lyrics_anki_app/core/utils/jlpt_utils.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selection_manager.g.dart';

class SelectionState {
  const SelectionState({
    this.vocabIndices = const {},
    this.grammarIndices = const {},
    this.kanjiIndices = const {},
  });

  final Set<int> vocabIndices;
  final Set<int> grammarIndices;
  final Set<int> kanjiIndices;

  SelectionState copyWith({
    Set<int>? vocabIndices,
    Set<int>? grammarIndices,
    Set<int>? kanjiIndices,
  }) {
    return SelectionState(
      vocabIndices: vocabIndices ?? this.vocabIndices,
      grammarIndices: grammarIndices ?? this.grammarIndices,
      kanjiIndices: kanjiIndices ?? this.kanjiIndices,
    );
  }

  bool isAllSelected(AnalysisResult analysis) {
    if (analysis.vocabs.isEmpty &&
        analysis.grammar.isEmpty &&
        analysis.kanji.isEmpty) {
      return false;
    }
    return vocabIndices.length == analysis.vocabs.length &&
        grammarIndices.length == analysis.grammar.length &&
        kanjiIndices.length == analysis.kanji.length;
  }

  bool isLevelSelected(AnalysisResult analysis, String level) {
    final target = normalizeJlptLevel(level) ?? level.trim().toUpperCase();
    return _matchesAll(analysis, (lvl) => lvl == target);
  }

  bool isOtherSelected(AnalysisResult analysis) {
    return _matchesAll(analysis, (lvl) => lvl == null);
  }

  bool _matchesAll(
    AnalysisResult analysis,
    bool Function(String? normalizedLevel) predicate,
  ) {
    final matched = SelectionManager.collectMatchingIndices(
      analysis,
      predicate,
    );
    if (matched.vocab.isEmpty &&
        matched.grammar.isEmpty &&
        matched.kanji.isEmpty) {
      return false;
    }
    return matched.vocab.every(vocabIndices.contains) &&
        matched.grammar.every(grammarIndices.contains) &&
        matched.kanji.every(kanjiIndices.contains);
  }
}

enum SelectionType { vocab, grammar, kanji }

@riverpod
class SelectionManager extends _$SelectionManager {
  @override
  SelectionState build() => const SelectionState();

  static ({Set<int> vocab, Set<int> grammar, Set<int> kanji})
  collectMatchingIndices(
    AnalysisResult analysis,
    bool Function(String? normalizedLevel) predicate,
  ) {
    final vocab = <int>{};
    for (var i = 0; i < analysis.vocabs.length; i++) {
      final v = analysis.vocabs[i];
      if (predicate(effectiveVocabJlpt(v.jlptV, v.jlptK))) {
        vocab.add(i);
      }
    }

    final grammar = <int>{};
    for (var i = 0; i < analysis.grammar.length; i++) {
      if (predicate(normalizeJlptLevel(analysis.grammar[i].level))) {
        grammar.add(i);
      }
    }

    final kanji = <int>{};
    for (var i = 0; i < analysis.kanji.length; i++) {
      if (predicate(normalizeJlptLevel(analysis.kanji[i].level))) {
        kanji.add(i);
      }
    }

    return (vocab: vocab, grammar: grammar, kanji: kanji);
  }

  void toggle(SelectionType type, int index, {bool? force}) {
    switch (type) {
      case SelectionType.vocab:
        state = state.copyWith(
          vocabIndices: _toggleSet(state.vocabIndices, index, force: force),
        );
      case SelectionType.grammar:
        state = state.copyWith(
          grammarIndices: _toggleSet(state.grammarIndices, index, force: force),
        );
      case SelectionType.kanji:
        state = state.copyWith(
          kanjiIndices: _toggleSet(state.kanjiIndices, index, force: force),
        );
    }
  }

  Set<int> _toggleSet(Set<int> current, int index, {bool? force}) {
    if (force ?? false) {
      return {...current, index};
    } else if (force != null) {
      return {...current}..remove(index);
    }

    if (current.contains(index)) {
      return {...current}..remove(index);
    } else {
      return {...current, index};
    }
  }

  void toggleLevel(
    AnalysisResult analysis,
    String level, {
    required bool select,
  }) {
    final target = normalizeJlptLevel(level) ?? level.trim().toUpperCase();
    _applyBatch(analysis, (lvl) => lvl == target, select: select);
  }

  void toggleOther(AnalysisResult analysis, {required bool select}) {
    _applyBatch(analysis, (lvl) => lvl == null, select: select);
  }

  void _applyBatch(
    AnalysisResult analysis,
    bool Function(String? normalizedLevel) predicate, {
    required bool select,
  }) {
    final matched = collectMatchingIndices(analysis, predicate);
    if (select) {
      state = state.copyWith(
        vocabIndices: {...state.vocabIndices, ...matched.vocab},
        grammarIndices: {...state.grammarIndices, ...matched.grammar},
        kanjiIndices: {...state.kanjiIndices, ...matched.kanji},
      );
    } else {
      state = state.copyWith(
        vocabIndices: {...state.vocabIndices}..removeAll(matched.vocab),
        grammarIndices: {...state.grammarIndices}..removeAll(matched.grammar),
        kanjiIndices: {...state.kanjiIndices}..removeAll(matched.kanji),
      );
    }
  }

  void toggleAll(AnalysisResult analysis, {required bool select}) {
    if (select) {
      state = SelectionState(
        vocabIndices: List.generate(analysis.vocabs.length, (i) => i).toSet(),
        grammarIndices: List.generate(
          analysis.grammar.length,
          (i) => i,
        ).toSet(),
        kanjiIndices: List.generate(analysis.kanji.length, (i) => i).toSet(),
      );
    } else {
      state = const SelectionState();
    }
  }

  void clear() {
    state = const SelectionState();
  }
}
