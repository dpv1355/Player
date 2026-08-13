import 'package:flutter_test/flutter_test.dart';
import 'package:pro_music_player/models/proxy_server.dart';
import 'package:pro_music_player/services/proxy_service.dart';

void main() {
  ProxyServer unreachableServer() => ProxyServer(
        id: 'srv',
        name: 'سرور تستی',
        // آدرس رزرو‌شده برای مستندسازی؛ اتصال TCP به آن برقرار نمی‌شود.
        host: '192.0.2.1',
        port: 443,
        protocol: 'vless',
        country: 'DE',
      );

  test('در دسترس نبودن سرورها isConnecting را آزاد و lastError را پر می‌کند',
      () async {
    final service = ProxyService(servers: [unreachableServer()]);

    await service.autoConnectBest(recheckInterval: const Duration(hours: 1));

    expect(service.isConnecting, isFalse);
    expect(service.activeServer, isNull);
    expect(service.lastError, isNotNull);
    expect(service.servers.single.lastPingError, isNotNull);

    service.dispose();
  });

  test('لیست خالی سرورها خطای واضح می‌دهد و برنامه را نمی‌خواباند', () async {
    final service = ProxyService(servers: []);

    await service.autoConnectBest(recheckInterval: const Duration(hours: 1));

    expect(service.isConnecting, isFalse);
    expect(service.lastError?.message, contains('هیچ سروری'));

    service.dispose();
  });
}
