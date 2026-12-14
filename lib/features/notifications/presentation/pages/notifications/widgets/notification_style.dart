import 'package:flutter/material.dart';

/// Every colour, size and text style of the notifications screen, in one place.
/// Change a look here and it changes everywhere.
abstract final class NotificationStyle {
  // ---- background scrim (dims the stars so text stays readable)
  static const Color scrimTop = Color(0x8C0A0D26); //     #0A0D26 at 55%
  static const Color scrimBottom = Color(0xCC0E1234); //  #0E1234 at 80%
  static const Color footerFade = Color(0xEB0E1234); //   #0E1234 at 92%

  // ---- card surfaces
  static const double cardRadius = 22;
  static const double cardGap = 10;
  static const Color unreadFill = Color(0xF0262E6B); //   #262E6B at 94%
  static const Color unreadBorder = Color(0x6196AFFF); // #96AFFF at 38%
  static const Color readFill = Color(0xD11A2150); //     #1A2150 at 82%
  static const Color readBorder = Color(0x17FFFFFF); //   white at 9%
  static const LinearGradient unreadSheen = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x12FFFFFF), Color(0x00FFFFFF)],
    stops: [0, .45],
  );
  static const Color sheetFill = Color(0xFF1A2150);

  // ---- icon badge
  static const double badgeSize = 44;
  static const double badgeRadius = 14;
  static const Color badgeIcon = Color(0xFF14123F);
  static const Color badgeGrey = Color(0xFF9AA0C0);

  // ---- unread dot
  static const Color dot = Color(0xFF7DB7FF);
  static const Color dotHalo = Color(0x387DB7FF); // 22%

  // ---- status pills (fill is the text colour at about 16%)
  static const Color skyFill = Color(0x297DB7FF);
  static const Color skyText = Color(0xFFA9D2FF);
  static const Color amberFill = Color(0x29FFC46B);
  static const Color amberText = Color(0xFFFFC46B);
  static const Color redFill = Color(0x29FF8A8A);
  static const Color redText = Color(0xFFFF9A9A);
  static const Color neutralFill = Color(0x14FFFFFF);
  static const Color neutralText = Color(0xFFA3ACD6);

  // ---- text colours
  static const Color link = Color(0xFF8FC4FF);
  static const Color sectionText = Color(0xFF9FB0E8);
  static const Color metaText = Color(0xFFA9B2DC);
  static const Color metaCityText = Color(0xFFD6DBF5);
  static const Color disclaimerText = Color(0xFF8D97C7);

  // ---- text styles
  static const TextStyle screenTitle = TextStyle(
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );
  static const TextStyle markAll = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: link,
  );
  static const TextStyle section = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: .8,
    color: sectionText,
  );
  static const TextStyle meta = TextStyle(
    fontSize: 12.5,
    height: 18 / 12.5,
    color: metaText,
  );
  static const TextStyle metaCity = TextStyle(
    fontWeight: FontWeight.w600,
    color: metaCityText,
  );
  static const TextStyle disclaimer = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    color: disclaimerText,
  );

  /// Unread rows are bold and bright; read rows are calmer.
  static TextStyle title(bool unread) => TextStyle(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
        color: unread ? Colors.white : const Color(0xFFE4E8FF),
      );

  static TextStyle description(bool unread) => TextStyle(
        fontSize: 14,
        height: 20 / 14,
        color: unread ? const Color(0xFFD6DBF5) : const Color(0xFFAEB6DD),
      );

  static TextStyle ago(bool unread) => TextStyle(
        fontSize: 12.5,
        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
        color: unread ? link : const Color(0xFF8A94C4),
      );
}
