import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:injectable/injectable.dart';

/// Triggers Google Play's native In-App Update modal on Android when the app
/// is installed from Google Play and a newer version is available.
@lazySingleton
class InAppUpdateService {
  bool _handledByPlayStore = false;

  bool get handledByPlayStore => _handledByPlayStore;

  Future<bool> checkAndUpdateIfAvailable() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return false;
      }

      if (info.flexibleUpdateAllowed) {
        _handledByPlayStore = true;
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
        }
        return true;
      }

      if (info.immediateUpdateAllowed) {
        _handledByPlayStore = true;
        await InAppUpdate.performImmediateUpdate();
        return true;
      }
    } catch (e) {
      debugPrint('[InAppUpdate] checkForUpdate skipped: $e');
    }

    return false;
  }
}
