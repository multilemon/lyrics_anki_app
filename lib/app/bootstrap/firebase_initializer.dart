import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:lyrics_anki_app/core/config/env.dart';
import 'package:lyrics_anki_app/core/services/logger_service.dart';
import 'package:lyrics_anki_app/firebase_options.dart';

class FirebaseInitializer {
  const FirebaseInitializer._();

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      try {
        await FirebaseAppCheck.instance.activate(
          providerWeb: ReCaptchaEnterpriseProvider(Env.recaptchaSiteKey),
          providerAndroid: kDebugMode
              ? const AndroidDebugProvider()
              : const AndroidPlayIntegrityProvider(),
          providerApple: kDebugMode
              ? const AppleDebugProvider()
              : const AppleAppAttestWithDeviceCheckFallbackProvider(),
        );
      } on Object catch (e) {
        if (!e.toString().contains('already-initialized')) {
          rethrow;
        }
      }
    } on Object catch (e, st) {
      talker.error('Firebase initialization failed', e, st);
    }
  }
}
