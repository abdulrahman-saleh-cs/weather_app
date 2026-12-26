import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// The only file that uses `home_widget`: hands the weather to the phone's
/// widgets. iOS only for now; Android comes in the next step.
class WidgetBridge {
  /// Must be the same as in Xcode and in DaycastWidget.swift.
  static const appGroupId = 'group.com.abdulrahman.daycast';
  static const _iosWidget = 'DaycastWidget';

  static Future<void> send(Map<String, String> values) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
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
