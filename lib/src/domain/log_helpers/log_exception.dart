/// Custom exception for log-domain failures.
///
/// {@category Utilities}
class LogException(
  /// Failure description.
  final String message,
) implements Exception {
  @override
  /// Human-readable exception string.
  String toString() => 'LogException: $message';
}

class LoggerTypeNotFoundException implements Exception {
  new(this.message, this.exception);
  final String message;
  final Object? exception;
  @override
  String toString() => 'LoggerTypeNotFoundException: $message';
}
