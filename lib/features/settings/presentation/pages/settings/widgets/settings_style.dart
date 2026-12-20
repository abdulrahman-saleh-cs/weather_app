import 'package:flutter/material.dart';

/// Every colour, size and text style of the settings screen, in one place.
/// The surfaces and the section colour are the ones of the notifications
/// screen, so both screens look like one family.
abstract final class SettingsStyle {
  static const double maxContentWidth = 560;

  // ---- cards
  static const double cardRadius = 20;
  static const Color cardFill = Color(0xE61A2150); //     #1A2150 at 90%
  static const Color cardBorder = Color(0x1FFFFFFF); //   white at 12%
  static const Color divider = Color(0x14FFFFFF); //      white at 8%

  // ---- text colours
  static const Color sectionText = Color(0xFF9FB0E8);
  static const Color helperText = Color(0xFFA9B2DC);
  static const Color valueText = Color(0xFFA9D2FF);

  // ---- segmented control
  static const Color segmentTrack = Color(0x14FFFFFF); //     white at 8%
  static const Color segmentSelectedFill = Color(0x665C8DFF); // blue tint
  static const Color segmentSelectedEdge = Color(0xB396AFFF); // thin bright edge
  static const double segmentHeight = 32;
  static const double segmentRadius = 10;

  // ---- switch
  static const Color switchOn = Color(0xFF4F8DF7); //     blue track when ON
  static const Color switchOff = Color(0xFF4A5075);

  // ---- destructive button and dialog
  static const Color dangerText = Color(0xFFFF9A9A);
  static const Color dangerFill = Color(0x33FF8A8A);
  static const Color dangerEdge = Color(0x66FF8A8A);
  static const Color dialogFill = Color(0xFF1A2150);
  static const Color neutralButtonFill = Color(0xFF2E3566);
  static const Color neutralButtonEdge = Color(0x29FFFFFF);

  // ---- text styles
  static const TextStyle screenTitle = TextStyle(
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
  static const TextStyle section = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: .8,
    color: sectionText,
  );
  static const TextStyle label = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
  static const TextStyle helper = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    color: helperText,
  );
  static const TextStyle value = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    color: valueText,
  );
  static const TextStyle dialogTitle = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
  static const TextStyle dialogBody = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    color: Color(0xFFD6DBF5),
  );
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
}
