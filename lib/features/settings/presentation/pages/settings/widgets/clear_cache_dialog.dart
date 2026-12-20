import 'package:flutter/material.dart';
import 'settings_style.dart';

/// Asks before the cached weather is removed. Returns `true` only when the
/// user taps "Clear".
Future<bool?> showClearCacheDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => const _ClearCacheDialog(),
  );
}

class _ClearCacheDialog extends StatelessWidget {
  const _ClearCacheDialog();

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
              const Text('Clear cached data?', style: SettingsStyle.dialogTitle),
              const SizedBox(height: 8),
              const Text(
                'This removes the weather saved on this phone. Your cities, '
                'notifications and settings stay. Fresh weather loads when '
                'you are online.',
                style: SettingsStyle.dialogBody,
              ),
              const SizedBox(height: 20),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: _DialogButton(
                      label: 'Cancel',
                      fill: SettingsStyle.neutralButtonFill,
                      edge: SettingsStyle.neutralButtonEdge,
                      textColor: Colors.white,
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  Expanded(
                    child: _DialogButton(
                      label: 'Clear',
                      fill: SettingsStyle.dangerFill,
                      edge: SettingsStyle.dangerEdge,
                      textColor: SettingsStyle.dangerText,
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
              style: SettingsStyle.button.copyWith(color: textColor),
            ),
          ),
        ),
      ),
    );
  }
}
