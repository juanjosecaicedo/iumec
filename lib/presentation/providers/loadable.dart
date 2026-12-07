import '../../core/errors/failures.dart';

/// One piece of remote data with its loading and error state.
class Loadable<T> {
  T? value;
  bool loading = false;
  String? error;

  /// Fetches into this slot. [silent] keeps the current value on screen (no
  /// spinner) and keeps it when the fetch fails. [notify] repaints listeners.
  Future<void> run(
    Future<T> Function() fetch, {
    required String fallbackError,
    required void Function() notify,
    bool silent = false,
  }) async {
    if (loading) return;
    final quiet = silent && value != null;
    loading = true;
    if (!quiet) {
      error = null;
      notify();
    }
    try {
      value = await fetch();
      error = null;
    } on Failure catch (f) {
      if (!quiet) error = f.message;
    } catch (_) {
      if (!quiet) error = fallbackError;
    } finally {
      loading = false;
      notify();
    }
  }
}
