/// Other ways the same Arabic name is often written, most likely first. The
/// search matches letters exactly, so "اسطنبول" and "إسطنبول" differ for it.
/// Empty for a query without Arabic letters.
List<String> arabicSpellings(String query) {
  if (!RegExp(r'[\u0621-\u064A]').hasMatch(query)) return const [];

  final plain = query.replaceAll(RegExp('[أإآ]'), 'ا');
  String swapEnd(String text, String a, String b) => text.endsWith(a)
      ? '${text.substring(0, text.length - 1)}$b'
      : text.endsWith(b)
      ? '${text.substring(0, text.length - 1)}$a'
      : text;

  final variants = <String>{
    plain,
    if (plain.startsWith('ا') && !plain.startsWith('ال')) ...[
      'أ${plain.substring(1)}',
      'إ${plain.substring(1)}',
    ],
    swapEnd(query, 'ة', 'ه'),
    swapEnd(query, 'ى', 'ي'),
    query.startsWith('ال') ? query.substring(2) : 'ال$query',
  }..removeWhere((v) => v == query || v.length < 2);
  return variants.toList();
}
