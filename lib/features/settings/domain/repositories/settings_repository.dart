import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_repository.g.dart';

abstract interface class SettingsRepository {
  T get<T>(String key, T defaultValue);

  T? getNullable<T>(String key);

  Future<void> set<T>(String key, T value);

  Future<void> delete(String key);

  Map<String, dynamic> exportAll();

  Future<void> importAll(Map<String, dynamic> data);
}

class InMemorySettingsRepository implements SettingsRepository {
  final Map<String, dynamic> _store = {};

  @override
  T get<T>(String key, T defaultValue) {
    final value = _store[key];
    return value is T ? value : defaultValue;
  }

  @override
  T? getNullable<T>(String key) {
    final value = _store[key];
    return value is T ? value : null;
  }

  @override
  Future<void> set<T>(String key, T value) async {
    _store[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Map<String, dynamic> exportAll() => Map<String, dynamic>.from(_store);

  @override
  Future<void> importAll(Map<String, dynamic> data) async {
    _store.addAll(data);
  }
}

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  return InMemorySettingsRepository();
}
