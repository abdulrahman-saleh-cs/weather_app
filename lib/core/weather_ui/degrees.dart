/// A temperature such as `-7°`. The invisible marks around it keep the minus
/// sign in front in right-to-left text.
String degrees(int value) => '\u200E$value°\u200E';
