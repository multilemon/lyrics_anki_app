abstract class Env {
  static const String recaptchaSiteKey = String.fromEnvironment(
    'RECAPTCHA_SITE_KEY',
    defaultValue: '6LeJBkksAAAAAPtCvtySXr4qr5F7T2o9m0tBr7tF',
  );
}
