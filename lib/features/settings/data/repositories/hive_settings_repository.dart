import 'package:hive_ce/hive.dart';
import 'package:lyrics_anki_app/features/settings/domain/repositories/settings_repository.dart';

class HiveSettingsRepository implements SettingsRepository {
  HiveSettingsRepository(this._box);

  static const String boxName = 'settings';

  final Box<dynamic> _box;

  @override
  T get<T>(String key, T defaultValue) {
    final value = _box.get(key);
    return value is T ? value : defaultValue;
  }

  @override
  T? getNullable<T>(String key) {
    final value = _box.get(key);
    return value is T ? value : null;
  }

  @override
  Future<void> set<T>(String key, T value) async {
    await _box.put(key, value);
  }

  @override
  Future<void> delete(String key) async {
    await _box.delete(key);
  }

  @override
  Map<String, dynamic> exportAll() {
    final result = <String, dynamic>{};
    for (final key in _box.keys) {
      result[key.toString()] = _box.get(key);
    }
    return result;
  }

  @override
  Future<void> importAll(Map<String, dynamic> data) async {
    for (final entry in data.entries) {
      await _box.put(entry.key, entry.value);
    }
  }
}
