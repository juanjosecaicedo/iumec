abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión. Verifica tu red.']);
}

class ValidationFailure extends Failure {
  final Map<String, List<String>> fieldErrors;
  const ValidationFailure(super.message, {this.fieldErrors = const {}});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure(
      [super.message = 'No tienes permiso para realizar esta acción.']);
}

class TooManyRequestsFailure extends Failure {
  const TooManyRequestsFailure(
      [super.message = 'Demasiados intentos. Espera un momento.']);
}

class TwoFactorRequiredFailure extends Failure {
  final String challengeToken;
  const TwoFactorRequiredFailure(
    this.challengeToken, [
    super.message = 'Se requiere autenticación de dos factores.',
  ]);
}

/// The server refused because of a clash it can describe (HTTP 409), such as a
/// person already busy at that time. [details] is whatever the server listed.
class ConflictFailure extends Failure {
  final List<Map<String, dynamic>> details;
  final Map<String, dynamic> body;
  const ConflictFailure(super.message, {this.details = const [], this.body = const {}});
}

/// What the request was about no longer exists or no longer belongs to the
/// person (HTTP 404/403/410), such as a reassigned daily verse assignment.
class GoneFailure extends Failure {
  const GoneFailure(super.message);
}
