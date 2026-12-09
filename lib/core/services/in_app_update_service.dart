import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:injectable/injectable.dart';

/// Triggers Google Play's native In-App Update modal on Android when the app
/// is installed from Google Play and a newer version is available.
@lazySingleton
class InAppUpdateService with WidgetsBindingObserver {
  bool _isChecking = false;
  bool _started = false;

  void start() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android || _started) {
      return;
    }

    _started = true;
    WidgetsBinding.instance.addObserver(this);
    unawaited(checkAndUpdateIfAvailable());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(checkAndUpdateIfAvailable());
    }
  }

  Future<bool> checkAndUpdateIfAvailable() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    if (_isChecking) return false;

    _isChecking = true;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability ==
          UpdateAvailability.developerTriggeredUpdateInProgress) {
        await InAppUpdate.performImmediateUpdate();
        return true;
      }
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return false;
      }

      if (info.flexibleUpdateAllowed) {
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
        }
        return true;
      }

      if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return true;
      }
    } catch (e) {
      debugPrint('[InAppUpdate] checkForUpdate skipped: $e');
    } finally {
      _isChecking = false;
    }

    return false;
  }
}
