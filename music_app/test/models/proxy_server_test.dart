import 'package:flutter_test/flutter_test.dart';
import 'package:pro_music_player/models/proxy_server.dart';

void main() {
  group('ProxyServer', () {
    test('defaults to untested and unreachable', () {
      final server = ProxyServer(
        id: 'srv1',
        name: 'سرور آلمان',
        host: 'example.com',
        port: 443,
        protocol: 'vless',
        country: 'DE',
      );

      expect(server.lastPingMs, isNull);
      expect(server.isReachable, isFalse);
    });

    test('toMap omits the volatile ping state', () {
      final server = ProxyServer(
        id: 'srv1',
        name: 'سرور آلمان',
        host: 'example.com',
        port: 443,
        protocol: 'vless',
        country: 'DE',
        lastPingMs: 42,
        isReachable: true,
      );

      expect(server.toMap(), {
        'id': 'srv1',
        'name': 'سرور آلمان',
        'host': 'example.com',
        'port': 443,
        'protocol': 'vless',
        'country': 'DE',
      });
    });

    test('fromMap(toMap()) round-trips the persisted fields', () {
      final original = ProxyServer(
        id: 'srv2',
        name: 'سرور هلند',
        host: 'nl.example.com',
        port: 8443,
        protocol: 'vmess',
        country: 'NL',
        lastPingMs: 17,
        isReachable: true,
      );

      final restored = ProxyServer.fromMap(original.toMap());

      expect(restored.toMap(), original.toMap());
      expect(restored.lastPingMs, isNull);
      expect(restored.isReachable, isFalse);
    });
  });
}
