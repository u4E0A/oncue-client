import 'package:flutter_test/flutter_test.dart';
import 'package:oncue_client/core/config/scope_path.dart';
import 'package:oncue_client/core/config/server_instance.dart';

void main() {
  group('normalizeServerUrl', () {
    test('trims whitespace and trailing slashes', () {
      expect(
        normalizeServerUrl('  https://oncue.example.com/// '),
        'https://oncue.example.com',
      );
      expect(
        normalizeServerUrl('http://127.0.0.1:8000/'),
        'http://127.0.0.1:8000',
      );
    });

    test('preserves subpath prefix when self-hosted under a subpath', () {
      expect(
        normalizeServerUrl('https://team.example.com/oncue/'),
        'https://team.example.com/oncue',
      );
    });

    test('rejects invalid schemes and empty inputs', () {
      expect(() => normalizeServerUrl(''), throwsFormatException);
      expect(
        () => normalizeServerUrl('ftp://oncue.example.com'),
        throwsFormatException,
      );
      expect(
        () => normalizeServerUrl('oncue.example.com'),
        throwsFormatException,
      );
    });
  });

  group('encodeScopeIdPath', () {
    test('preserves slash in personal/{user_id} scope IDs', () {
      expect(encodeScopeIdPath('personal/u_123'), 'personal/u_123');
      expect(encodeScopeIdPath('team/sub scope'), 'team/sub%20scope');
    });
  });

  group('ServerInstance serialization', () {
    test('roundtrips instance list JSON', () {
      final list = [
        ServerInstance(
          id: 'inst_1',
          name: '主服务器',
          baseUrl: 'https://oncue.example.com',
          siteName: 'OnCue Studio',
          siteSubtitle: '团队协调',
          lastConnectedAt: DateTime.utc(2026, 12, 2, 10),
        ),
      ];
      final encoded = ServerInstance.encodeList(list);
      final decoded = ServerInstance.decodeList(encoded);
      expect(decoded, list);
      expect(decoded.first.displayLabel, 'OnCue Studio');
    });
  });
}
