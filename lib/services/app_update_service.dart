import 'dart:io';

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

/// Handles non-blocking Google Play In-App Updates (flexible update flow).
class AppUpdateService {
  static bool _hasCheckedThisSession = false;

  /// Checks Google Play for an available update once per app session and
  /// triggers a non-blocking flexible update prompt if one is available.
  static Future<void> checkForFlexibleUpdate(BuildContext context) async {
    if (_hasCheckedThisSession || !Platform.isAndroid) return;
    _hasCheckedThisSession = true;

    try {
      final AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable &&
          updateInfo.flexibleUpdateAllowed) {
        final AppUpdateResult result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'A new update has been downloaded and is ready to install.',
              ),
              duration: const Duration(seconds: 10),
              action: SnackBarAction(
                label: 'Restart',
                onPressed: () {
                  InAppUpdate.completeFlexibleUpdate().catchError((e) {
                    debugPrint('AppUpdateService: completeFlexibleUpdate error: $e');
                  });
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      // Fails silently on debug/sideloaded builds (e.g. ERROR_APP_NOT_OWNED)
      debugPrint('AppUpdateService: checkForFlexibleUpdate skipped: $e');
    }
  }
}

