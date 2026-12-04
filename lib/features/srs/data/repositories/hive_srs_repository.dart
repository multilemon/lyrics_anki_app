import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_card.dart';
import 'package:lyrics_anki_app/features/srs/domain/entities/srs_stats.dart';
import 'package:lyrics_anki_app/features/srs/domain/repositories/srs_repository.dart';

class HiveSrsRepository implements SrsRepository {
  HiveSrsRepository(this._box) {
    _emitCurrent();
  }

  static const String boxName = 'srs_cards_v1';
  final Box<SrsCard> _box;

  final _streamController = StreamController<List<SrsCard>>.broadcast();

  void _emitCurrent() {
    _streamController.add(_box.values.toList());
  }

  @override
  List<SrsCard> getAllCards() => _box.values.toList();

  @override
  List<SrsCard> getDueCards() {
    final now = DateTime.now();
    return _box.values.where((card) => card.isDueAt(now)).toList();
  }

  @override
  Future<void> saveCard(SrsCard card) async {
    await _box.put(card.word, card);
    _emitCurrent();
  }

  @override
  Future<void> deleteCard(String word) async {
    await _box.delete(word);
    _emitCurrent();
  }

  @override
  Future<void> clearAll() async {
    await _box.clear();
    _emitCurrent();
  }

  @override
  SrsStats getStats() {
    final cards = getAllCards();
    final now = DateTime.now();

    final uniqueSongs = cards
        .map((c) => c.songTitle)
        .where((title) => title != null)
        .toSet()
        .length;

    final jlptCounts = <String, int>{};
    for (final card in cards) {
      if (card.jlptV != null) {
        jlptCounts[card.jlptV!] = (jlptCounts[card.jlptV!] ?? 0) + 1;
      }
    }

    return SrsStats(
      total: cards.length,
      due: cards.where((c) => c.isDueAt(now)).length,
      newCards: cards.where((c) => c.repetitions == 0).length,
      suspended: cards.where((c) => c.isSuspended).length,
      songs: uniqueSongs,
      jlpt: jlptCounts,
    );
  }

  @override
  Stream<List<SrsCard>> watchCards() => _streamController.stream;
}
