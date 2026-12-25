import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// The only file that uses `home_widget`: hands the weather to the phone's
/// widgets. iOS only for now; Android comes in the next step.
class WidgetBridge {
  /// Must be the same as in Xcode and in DaycastWidget.swift.
  static const appGroupId = 'group.com.abdulrahman.daycast';
  static const _iosWidget = 'DaycastWidget';

  /// Sideload tools rename the group, so read the real name from the signing
  /// profile inside the installed app.
  static Future<String> _realGroupId() async {
    try {
      final app = File(Platform.resolvedExecutable).parent.path;
      final bytes = await File('$app/embedded.mobileprovision').readAsBytes();
      final match = RegExp(
        r'<string>(group\.com\.abdulrahman\.daycast[^<]*)</string>',
      ).firstMatch(latin1.decode(bytes));
      return match?.group(1) ?? appGroupId;
    } catch (_) {
      return appGroupId;
    }
  }

  static Future<void> send(Map<String, String> values) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await HomeWidget.setAppGroupId(await _realGroupId());
      for (final entry in values.entries) {
        await HomeWidget.saveWidgetData<String>(entry.key, entry.value);
      }
      await HomeWidget.updateWidget(iOSName: _iosWidget);
    } catch (e) {
      // A widget problem must never break the app.
      debugPrint('WidgetBridge: $e');
    }
  }
}
