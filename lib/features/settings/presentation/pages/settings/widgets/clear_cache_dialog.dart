import 'package:flutter/material.dart';
import 'settings_confirm_dialog.dart';

/// Asks before the cached weather is removed. Returns `true` only when the
/// user taps "Clear".
Future<bool?> showClearCacheDialog(BuildContext context) {
  return showSettingsConfirmDialog(
    context,
    title: 'Clear cached data?',
    message:
        'This removes the weather saved on this phone. Your cities, '
        'notifications and settings stay. Fresh weather loads when you are '
        'online.',
    cancelLabel: 'Cancel',
    confirmLabel: 'Clear',
    destructive: true,
  );
}
