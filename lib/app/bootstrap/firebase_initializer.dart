import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:lyrics_anki_app/app/bootstrap/app_check_storage_stub.dart'
    if (dart.library.js_interop) 'package:lyrics_anki_app/app/bootstrap/app_check_storage_web.dart';
import 'package:lyrics_anki_app/core/config/env.dart';
import 'package:lyrics_anki_app/core/services/logger_service.dart';
import 'package:lyrics_anki_app/firebase_options.dart';

class FirebaseInitializer {
  const FirebaseInitializer._();

  static bool _isFirebaseInitialized = false;
  static bool _isAppCheckActivated = false;

  /// Whether Firebase App Check activation has completed successfully.
  static bool get isAppCheckActivated => _isAppCheckActivated;

  @visibleForTesting
  static void resetForTesting() {
    _isFirebaseInitialized = false;
    _isAppCheckActivated = false;
  }

  static Future<void> initialize() {
    return initializeWith(
      clearStorage: clearCachedAppCheckConfig,
      initFirebase: () => Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ),
      activateAppCheck: () => FirebaseAppCheck.instance.activate(
        providerWeb: ReCaptchaV3Provider(Env.recaptchaSiteKey),
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
        providerApple: kDebugMode
            ? const AppleDebugProvider()
            : const AppleAppAttestWithDeviceCheckFallbackProvider(),
      ),
    );
  }

  /// Ensures Firebase and App Check are activated before calling Firebase AI.
  ///
  /// Returns immediately when activation already succeeded; otherwise retries
  /// initialization.
  static Future<void> ensureAppCheckActivated() async {
    if (_isAppCheckActivated) {
      return;
    }
    await initialize();
  }

  @visibleForTesting
  static Future<void> initializeWith({
    required VoidCallback clearStorage,
    required Future<void> Function() initFirebase,
    required Future<void> Function() activateAppCheck,
  }) async {
    try {
      if (!_isFirebaseInitialized) {
        clearStorage();
        await initFirebase();
        _isFirebaseInitialized = true;
      }

      if (!_isAppCheckActivated) {
        try {
          await activateAppCheck();
          _isAppCheckActivated = true;
        } on Object catch (e, st) {
          if (e.toString().contains('already-initialized')) {
            talker.warning(
              'Firebase App Check reported already-initialized',
              e,
              st,
            );
          } else {
            rethrow;
          }
        }
      }
    } on Object catch (e, st) {
      talker.error('Firebase initialization failed', e, st);
    }
  }
}
