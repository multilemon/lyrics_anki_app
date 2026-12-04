import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_form_signal_provider.g.dart';

/// Incremented to signal HomePage to clear its song/artist text fields.
@riverpod
class ClearHomeFormSignal extends _$ClearHomeFormSignal {
  @override
  int build() => 0;

  void increment() => state++;
}
