import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'notification_style.dart';

/// "NEW · 2" or "EARLIER": small capitals, letter-spaced.
class NotificationSectionHeader extends StatelessWidget {
  const NotificationSectionHeader({
    super.key,
    required this.label,
    this.count,
    this.topGap = 18,
  });

  final String label;

  /// Shown after the label when given: `NEW · 2`.
  final int? count;

  /// Space above the header.
  final double topGap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4, topGap, 4, 8),
      child: Text(
        count == null ? label : '$label · $count',
        style: NotificationStyle.section.arabicSafe(context),
      ),
    );
  }
}
