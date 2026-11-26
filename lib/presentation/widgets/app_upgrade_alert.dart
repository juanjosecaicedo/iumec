import 'package:material_ui/material_ui.dart';
import 'package:upgrader/upgrader.dart';

import '../../core/di/injection.dart';
import '../../core/services/in_app_update_service.dart';
import '../../design_system.dart';

/// Upgrade-available dialog styled to match the Lumina Faith design system.
class AppUpgradeAlert extends UpgradeAlert {
  AppUpgradeAlert({
    super.key,
    super.upgrader,
    super.child,
    super.showIgnore,
    super.showLater,
    super.showReleaseNotes,
    super.barrierDismissible,
  });

  @override
  UpgradeAlertState createState() => _AppUpgradeAlertState();
}

class _AppUpgradeAlertState extends UpgradeAlertState {
  @override
  void showTheDialog({
    Key? key,
    required BuildContext context,
    required String? title,
    required String message,
    required String? releaseNotes,
    required bool barrierDismissible,
    required UpgraderMessages messages,
  }) {
    // Play's flexible update can be dismissed, so a required one is still shown.
    if (sl<InAppUpdateService>().handledByPlayStore &&
        !widget.upgrader.blocked()) {
      return;
    }
    super.showTheDialog(
      key: key,
      context: context,
      title: title,
      message: message,
      releaseNotes: releaseNotes,
      barrierDismissible: barrierDismissible,
      messages: messages,
    );
  }

  @override
  Widget alertDialog(
    Key? key,
    String title,
    String message,
    String? releaseNotes,
    BuildContext context,
    bool cupertino,
    UpgraderMessages messages,
  ) {
    final isBlocked = widget.upgrader.blocked();
    final showIgnore = isBlocked ? false : widget.showIgnore;
    final showLater = isBlocked ? false : widget.showLater;

    return Dialog(
      key: key,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 32, bottom: 24),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.system_update_rounded,
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      title,
                      key: const Key('upgrader.dialog.title'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, style: Theme.of(context).textTheme.bodyMedium!),
                      if (widget.showPrompt) ...[
                        const SizedBox(height: 12),
                        Text(
                          messages.message(UpgraderMessage.prompt) ?? '',
                          style: Theme.of(context).textTheme.bodyMedium!,
                        ),
                      ],
                      if (releaseNotes != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusMd,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                messages.message(
                                      UpgraderMessage.releaseNotes,
                                    ) ??
                                    '',
                                style: Theme.of(context).textTheme.labelMedium!,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                releaseNotes,
                                style: Theme.of(context).textTheme.bodySmall!,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          onUserUpdated(context, !widget.upgrader.blocked()),
                      child: Text(
                        messages.message(UpgraderMessage.buttonTitleUpdate) ??
                            '',
                      ),
                    ),
                  ),
                  if (showLater || showIgnore) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (showLater)
                          Expanded(
                            child: TextButton(
                              onPressed: () => onUserLater(context, true),
                              child: Text(
                                messages.message(
                                      UpgraderMessage.buttonTitleLater,
                                    ) ??
                                    '',
                              ),
                            ),
                          ),
                        if (showIgnore)
                          Expanded(
                            child: TextButton(
                              onPressed: () => onUserIgnored(context, true),
                              child: Text(
                                messages.message(
                                      UpgraderMessage.buttonTitleIgnore,
                                    ) ??
                                    '',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
