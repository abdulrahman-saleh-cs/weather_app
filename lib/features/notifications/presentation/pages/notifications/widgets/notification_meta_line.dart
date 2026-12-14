import 'package:flutter/material.dart';
import 'notification_style.dart';

/// "Benghazi · Tue, 7 AM – 8 AM" with the city in bold.
class NotificationMetaLine extends StatelessWidget {
  const NotificationMetaLine({
    super.key,
    required this.cityName,
    required this.whenText,
  });

  final String cityName;
  final String whenText;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: NotificationStyle.meta,
        children: [
          TextSpan(text: cityName, style: NotificationStyle.metaCity),
          TextSpan(text: ' · $whenText'),
        ],
      ),
    );
  }
}
