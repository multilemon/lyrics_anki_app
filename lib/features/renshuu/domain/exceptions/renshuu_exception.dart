class RenshuuApiException implements Exception {
  const RenshuuApiException(
    this.message, {
    this.statusCode,
    this.isAuthError = false,
    this.isRateLimited = false,
  });

  final String message;
  final int? statusCode;
  final bool isAuthError;
  final bool isRateLimited;

  @override
  String toString() => message;
}
