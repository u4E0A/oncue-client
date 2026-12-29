/// Port of `oncue-core/core/clients/web/src/lib/textWidth.ts`.
const int kMaxTitleVisualUnits = 30;
const int kMaxChecklistItems = 3;
const int kMaxChecklistItemVisualUnits = 50;

int charVisualWidth(int codePoint) {
  if ((codePoint >= 0x1100 && codePoint <= 0x115F) ||
      codePoint == 0x2329 ||
      codePoint == 0x232A ||
      (codePoint >= 0x2E80 && codePoint <= 0xA4CF && codePoint != 0x303F) ||
      (codePoint >= 0xAC00 && codePoint <= 0xD7A3) ||
      (codePoint >= 0xF900 && codePoint <= 0xFAFF) ||
      (codePoint >= 0xFE10 && codePoint <= 0xFE19) ||
      (codePoint >= 0xFE30 && codePoint <= 0xFE6F) ||
      (codePoint >= 0xFF00 && codePoint <= 0xFF60) ||
      (codePoint >= 0xFFE0 && codePoint <= 0xFFE6) ||
      (codePoint >= 0x1F300 && codePoint <= 0x1FAFF) ||
      (codePoint >= 0x20000 && codePoint <= 0x2FFFD) ||
      (codePoint >= 0x30000 && codePoint <= 0x3FFFD)) {
    return 2;
  }
  return 1;
}

int visualWidth(String text) {
  var total = 0;
  for (final cp in text.runes) {
    total += charVisualWidth(cp);
  }
  return total;
}

String clipToVisualWidth(String input, int maxUnits) {
  final buf = StringBuffer();
  var total = 0;
  for (final cp in input.runes) {
    final w = charVisualWidth(cp);
    if (total + w > maxUnits) break;
    buf.writeCharCode(cp);
    total += w;
  }
  return buf.toString().trim();
}
