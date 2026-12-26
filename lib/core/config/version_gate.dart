/// Returns true when a reported server version is strictly older than 0.4.0.
bool isServerVersionUnsupported(String? serverVersion) {
  if (serverVersion == null) return false;
  final cleaned = serverVersion
      .trim()
      .replaceFirst(RegExp(r'^v', caseSensitive: false), '')
      .split(RegExp(r'[+-]'))
      .first;
  final parts = cleaned.split('.');
  if (parts.length < 2) return false;
  final major = int.tryParse(parts[0]);
  final minor = int.tryParse(parts[1]);
  if (major == null || minor == null) return false;
  return major == 0 && minor < 4;
}
