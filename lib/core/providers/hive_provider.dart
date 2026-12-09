import 'package:hive_ce/hive.dart';
import 'package:lyrics_anki_app/features/lyrics/domain/entities/lyrics.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'hive_provider.g.dart';

@Riverpod(keepAlive: true)
Box<HistoryItem>? historyBox(Ref ref) => null;

@Riverpod(keepAlive: true)
Box<dynamic>? settingsBox(Ref ref) => null;
