/// Thrown when a Google Maps Platform web service fails or answers with an
/// error status.
class GoogleApiException implements Exception {
  /// Google's status, e.g. `REQUEST_DENIED` or `PERMISSION_DENIED`, or the
  /// HTTP status code when the answer has none.
  final String status;

  /// Google's error message, if any.
  final String? message;

  const GoogleApiException(this.status, [this.message]);

  @override
  String toString() =>
      'GoogleApiException($status${message == null ? '' : ': $message'})';
}
