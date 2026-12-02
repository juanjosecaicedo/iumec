import '../../core/errors/failures.dart';

/// Text shown for a failed worship organizer action. The caller passes it
/// through `context.tr`, so the fallback is Spanish.
String worshipOrganizeError(
  Object error, [
  String fallback = 'No se pudo completar la acción.',
]) {
  if (error is ValidationFailure) {
    final first = error.fieldErrors.values.expand((e) => e).firstOrNull;
    return first ?? error.message;
  }
  return error is Failure ? error.message : fallback;
}
