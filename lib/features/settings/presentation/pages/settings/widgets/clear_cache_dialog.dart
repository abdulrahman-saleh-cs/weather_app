import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'settings_confirm_dialog.dart';

/// Asks before the cached weather is removed. Returns `true` only when the
/// user taps "Clear".
Future<bool?> showClearCacheDialog(BuildContext context) {
  return showSettingsConfirmDialog(
    context,
    title: context.l10n.clearCacheTitle,
    message: context.l10n.clearCacheBody,
    cancelLabel: context.l10n.cancel,
    confirmLabel: context.l10n.clear,
    destructive: true,
  );
}
