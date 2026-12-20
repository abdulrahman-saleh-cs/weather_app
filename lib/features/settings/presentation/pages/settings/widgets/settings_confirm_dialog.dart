import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/platform/platform.dart';
import 'settings_style.dart';

/// A small two-button dialog in the look of the settings screen. Returns `true`
/// when the user taps the confirm button, `false` on cancel, `null` when it is
/// dismissed. With [destructive] the confirm button is red. On iPhones it is
/// the standard iOS alert; on Android it is the custom dialog below.
Future<bool?> showSettingsConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
  bool destructive = false,
}) {
  if (useIosStyle(context)) {
    return showCupertinoDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          CupertinoDialogAction(
            isDefaultAction: !destructive,
            isDestructiveAction: destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
  return showDialog<bool>(
    context: context,
    builder: (_) => _ConfirmDialog(
      title: title,
      message: message,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      destructive: destructive,
    ),
  );
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.destructive,
  });

  final String title, message, cancelLabel, confirmLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: SettingsStyle.dialogFill,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SettingsStyle.cardRadius),
        side: const BorderSide(color: SettingsStyle.cardBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: SettingsStyle.dialogTitle),
              const SizedBox(height: 8),
              Text(message, style: SettingsStyle.dialogBody),
              const SizedBox(height: 20),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: _DialogButton(
                      label: cancelLabel,
                      fill: SettingsStyle.neutralButtonFill,
                      edge: SettingsStyle.neutralButtonEdge,
                      textColor: Colors.white,
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  Expanded(
                    child: _DialogButton(
                      label: confirmLabel,
                      fill: destructive
                          ? SettingsStyle.dangerFill
                          : SettingsStyle.segmentSelectedFill,
                      edge: destructive
                          ? SettingsStyle.dangerEdge
                          : SettingsStyle.segmentSelectedEdge,
                      textColor: destructive
                          ? SettingsStyle.dangerText
                          : Colors.white,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.fill,
    required this.edge,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color fill, edge, textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: edge),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: SettingsStyle.button.copyWith(color: textColor),
            ),
          ),
        ),
      ),
    );
  }
}
