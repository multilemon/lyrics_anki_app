import 'package:flutter_test/flutter_test.dart';
import 'package:lyrics_anki_app/app/bootstrap/firebase_initializer.dart';

void main() {
  setUp(FirebaseInitializer.resetForTesting);

  group('FirebaseInitializer', () {
    test(
      'clears cached storage before initializing Firebase and activating '
      'App Check',
      () async {
        final callOrder = <String>[];

        await FirebaseInitializer.initializeWith(
          clearStorage: () => callOrder.add('clearStorage'),
          initFirebase: () async => callOrder.add('initFirebase'),
          activateAppCheck: () async => callOrder.add('activateAppCheck'),
        );

        expect(
          callOrder,
          equals(['clearStorage', 'initFirebase', 'activateAppCheck']),
        );
        expect(FirebaseInitializer.isAppCheckActivated, isTrue);
      },
    );

    test('is idempotent after successful initialization', () async {
      var clearCount = 0;
      var initCount = 0;
      var activateCount = 0;

      Future<void> runInit() => FirebaseInitializer.initializeWith(
        clearStorage: () => clearCount++,
        initFirebase: () async => initCount++,
        activateAppCheck: () async => activateCount++,
      );

      await runInit();
      await runInit();

      expect(clearCount, 1);
      expect(initCount, 1);
      expect(activateCount, 1);
      expect(FirebaseInitializer.isAppCheckActivated, isTrue);
    });

    test(
      'retries App Check activation when initial activation fails',
      () async {
        var initCount = 0;
        var activateCount = 0;

        await FirebaseInitializer.initializeWith(
          clearStorage: () {},
          initFirebase: () async => initCount++,
          activateAppCheck: () async {
            activateCount++;
            throw Exception('transient network error');
          },
        );

        expect(initCount, 1);
        expect(activateCount, 1);
        expect(FirebaseInitializer.isAppCheckActivated, isFalse);

        await FirebaseInitializer.initializeWith(
          clearStorage: () {},
          initFirebase: () async => initCount++,
          activateAppCheck: () async => activateCount++,
        );

        expect(initCount, 1);
        expect(activateCount, 2);
        expect(FirebaseInitializer.isAppCheckActivated, isTrue);
      },
    );

    test(
      'does not mark App Check activated when already-initialized is thrown',
      () async {
        await FirebaseInitializer.initializeWith(
          clearStorage: () {},
          initFirebase: () async {},
          activateAppCheck: () async {
            throw Exception('appCheck/already-initialized');
          },
        );

        expect(FirebaseInitializer.isAppCheckActivated, isFalse);
      },
    );
  });
}
