/// Thrown by `ChargePointsClient` when Open Charge Map does not answer with
/// the successful JSON reply the request expects: a status outside 2xx, a body
/// that is not JSON, or JSON of another shape.
///
/// It never carries the API key: if the reply echoes the key, the key is
/// replaced in [body] before the exception is built.
class ChargePointsException implements Exception {
  /// What went wrong, in one sentence.
  final String message;

  /// The HTTP status code of the reply.
  final int statusCode;

  /// The start of the reply body, as text, for diagnosis. For a rejected key
  /// Open Charge Map answers with the plain text `Invalid API key.`.
  final String body;

  const ChargePointsException(
    this.message, {
    required this.statusCode,
    required this.body,
  });

  @override
  String toString() =>
      'ChargePointsException: $message (status $statusCode): $body';
}
