import 'package:web/web.dart' as web;

const _appCheckStorageKeys = [
  'FlutterFire-[DEFAULT]-recaptchaType',
  'FlutterFire-[DEFAULT]-recaptchaSiteKey',
];

/// Clears cached FlutterFire App Check keys from browser storage before
/// `Firebase.initializeApp()` runs.
///
/// Prevents `firebase_app_check_web`'s `ensurePluginInitialized` hook from
/// pre-initializing the JS App Check SDK on a throwaway instance with stale
/// provider/key values, which otherwise causes `FirebaseAppCheck.instance.activate()`
/// to fail with `already-initialized` and leave its delegate uninitialized.
void clearCachedAppCheckConfig() {
  for (final key in _appCheckStorageKeys) {
    try {
      web.window.localStorage.removeItem(key);
    } on Object catch (_) {
      // Ignore storage access errors (e.g. restricted private browsing).
    }
    try {
      web.window.sessionStorage.removeItem(key);
    } on Object catch (_) {
      // Ignore storage access errors (e.g. restricted private browsing).
    }
  }
}
