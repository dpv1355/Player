import 'package:flutter_test/flutter_test.dart';
import 'package:pro_music_player/models/proxy_server.dart';
import 'package:pro_music_player/services/proxy_service.dart';

ProxyServer _server(String id) => ProxyServer(
      id: id,
      name: 'سرور $id',
      host: '$id.example.com',
      port: 443,
      protocol: 'vless',
      country: 'DE',
    );

/// یک [PingProbe] ساختگی که پینگ هر سرور را از روی شناسه آن برمی‌گرداند.
PingProbe _fakeProbe(Map<String, int?> pings) =>
    (server) async => pings[server.id];

void main() {
  group('ProxyService.autoConnectBest', () {
    test('connects to the reachable server with the lowest ping', () async {
      final servers = [_server('a'), _server('b'), _server('c')];
      final service = ProxyService(
        servers: servers,
        pingProbe: _fakeProbe({'a': 120, 'b': 40, 'c': 300}),
      );
      addTearDown(service.dispose);

      await service.autoConnectBest();

      expect(service.activeServer?.id, 'b');
      expect(service.isConnecting, isFalse);
      expect(servers.map((s) => s.lastPingMs), [120, 40, 300]);
      expect(servers.every((s) => s.isReachable), isTrue);
    });

    test('marks servers that fail to answer as unreachable and skips them',
        () async {
      final servers = [_server('a'), _server('b')];
      final service = ProxyService(
        servers: servers,
        pingProbe: _fakeProbe({'a': null, 'b': 90}),
      );
      addTearDown(service.dispose);

      await service.autoConnectBest();

      expect(servers.first.isReachable, isFalse);
      expect(servers.first.lastPingMs, isNull);
      expect(service.activeServer?.id, 'b');
    });

    test('stays disconnected when no server is reachable', () async {
      final service = ProxyService(
        servers: [_server('a'), _server('b')],
        pingProbe: _fakeProbe({'a': null, 'b': null}),
      );
      addTearDown(service.dispose);

      await service.autoConnectBest();

      expect(service.activeServer, isNull);
      expect(service.isConnecting, isFalse);
    });

    test('notifies listeners while connecting and after settling', () async {
      final service = ProxyService(
        servers: [_server('a')],
        pingProbe: _fakeProbe({'a': 10}),
      );
      addTearDown(service.dispose);

      final connectingFlags = <bool>[];
      service.addListener(() => connectingFlags.add(service.isConnecting));

      await service.autoConnectBest();

      expect(connectingFlags, [true, false]);
    });

    test('keeps the current server when a rival is not clearly faster',
        () async {
      final servers = [_server('a'), _server('b')];
      final pings = <String, int?>{'a': 100, 'b': 200};
      final service = ProxyService(
        servers: servers,
        pingProbe: (server) async => pings[server.id],
      );
      addTearDown(service.dispose);

      await service.autoConnectBest();
      expect(service.activeServer?.id, 'a');

      // 'b' فقط ۲۰ms بهتر است؛ کمتر از حاشیه ۳۰ میلی‌ثانیه‌ای سوییچ
      pings['b'] = 80;
      await service.autoConnectBest();

      expect(service.activeServer?.id, 'a');
    });

    test('switches when another server beats the active one by over 30ms',
        () async {
      final pings = <String, int?>{'a': 100, 'b': 200};
      final service = ProxyService(
        servers: [_server('a'), _server('b')],
        pingProbe: (server) async => pings[server.id],
      );
      addTearDown(service.dispose);

      await service.autoConnectBest();
      expect(service.activeServer?.id, 'a');

      pings['b'] = 20;
      await service.autoConnectBest();

      expect(service.activeServer?.id, 'b');
    });

    test('re-ranks the servers on every recheck interval', () async {
      var probeCalls = 0;
      final service = ProxyService(
        servers: [_server('a')],
        pingProbe: (server) async {
          probeCalls++;
          return 10;
        },
      );
      addTearDown(service.dispose);

      await service.autoConnectBest(
        recheckInterval: const Duration(milliseconds: 10),
      );
      expect(probeCalls, 1);

      await Future<void>.delayed(const Duration(milliseconds: 35));

      expect(probeCalls, greaterThan(1));
    });
  });

  group('ProxyService.disconnect', () {
    test('clears the active server and stops the periodic rechecks', () async {
      var probeCalls = 0;
      final service = ProxyService(
        servers: [_server('a')],
        pingProbe: (server) async {
          probeCalls++;
          return 10;
        },
      );
      addTearDown(service.dispose);

      await service.autoConnectBest(
        recheckInterval: const Duration(milliseconds: 10),
      );
      await service.disconnect();
      final callsAtDisconnect = probeCalls;

      expect(service.activeServer, isNull);

      await Future<void>.delayed(const Duration(milliseconds: 35));

      expect(probeCalls, callsAtDisconnect);
    });

    test('notifies listeners', () async {
      final service = ProxyService(
        servers: [_server('a')],
        pingProbe: _fakeProbe({'a': 10}),
      );
      addTearDown(service.dispose);

      var notifications = 0;
      service.addListener(() => notifications++);

      await service.disconnect();

      expect(notifications, 1);
    });
  });
}
