import 'dart:convert';

/// Validates and normalizes an OnCue server base URL.
///
/// Accepts `http://` or `https://` URLs, trims whitespace and trailing slashes,
/// and throws a [FormatException] when invalid.
String normalizeServerUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('INVALID_SERVER_URL_EMPTY');
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      !uri.hasScheme ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    throw const FormatException('INVALID_SERVER_URL_FORMAT');
  }
  final normalized = uri.replace(
    path: uri.path.replaceAll(RegExp(r'/+$'), ''),
    query: null,
    fragment: null,
  );
  var text = normalized.toString();
  if (text.endsWith('?')) {
    text = text.substring(0, text.length - 1);
  }
  return text.replaceAll(RegExp(r'/+$'), '');
}

/// Persisted connection metadata for a configured self-hosted OnCue instance.
class ServerInstance {
  const ServerInstance({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.siteName,
    this.siteSubtitle,
    this.lastConnectedAt,
  });

  final String id;
  final String name;
  final String baseUrl;
  final String? siteName;
  final String? siteSubtitle;
  final DateTime? lastConnectedAt;

  String get displayLabel {
    final site = siteName?.trim();
    if (site != null && site.isNotEmpty) return site;
    final cleanName = name.trim();
    if (cleanName.isNotEmpty) return cleanName;
    return baseUrl;
  }

  ServerInstance copyWith({
    String? id,
    String? name,
    String? baseUrl,
    String? siteName,
    String? siteSubtitle,
    DateTime? lastConnectedAt,
  }) {
    return ServerInstance(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      siteName: siteName ?? this.siteName,
      siteSubtitle: siteSubtitle ?? this.siteSubtitle,
      lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'base_url': baseUrl,
    'site_name': siteName,
    'site_subtitle': siteSubtitle,
    'last_connected_at': lastConnectedAt?.toIso8601String(),
  };

  factory ServerInstance.fromJson(Map<String, dynamic> json) {
    final rawLast = json['last_connected_at'] as String?;
    return ServerInstance(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      baseUrl: json['base_url'] as String,
      siteName: json['site_name'] as String?,
      siteSubtitle: json['site_subtitle'] as String?,
      lastConnectedAt: rawLast != null ? DateTime.tryParse(rawLast) : null,
    );
  }

  static String encodeList(List<ServerInstance> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<ServerInstance> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(ServerInstance.fromJson)
        .toList();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServerInstance &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          baseUrl == other.baseUrl &&
          siteName == other.siteName &&
          siteSubtitle == other.siteSubtitle &&
          lastConnectedAt == other.lastConnectedAt;

  @override
  int get hashCode =>
      Object.hash(id, name, baseUrl, siteName, siteSubtitle, lastConnectedAt);
}
