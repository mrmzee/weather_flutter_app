/// What went wrong. The UI turns it into a message in the user's language.
enum AppError {
  offline,
  timeout,
  rateLimited,
  server,
  unexpected,
  locationDisabled,
  locationDenied,
}

class AppException implements Exception {
  const AppException(this.error);

  final AppError error;

  @override
  String toString() => 'AppException(${error.name})';
}
