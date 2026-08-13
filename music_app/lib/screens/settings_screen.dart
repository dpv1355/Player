import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/proxy_service.dart';

/// تنظیمات — کاربر هیچ پروکسی‌ای را دستی وارد نمی‌کند؛
/// فقط وضعیت اتصال خودکار و لیست سرورهای شناخته‌شده را می‌بیند.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProxyService>(
      builder: (context, proxy, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: Icon(
                  proxy.activeServer != null
                      ? Icons.shield_moon
                      : Icons.shield_outlined,
                  color: proxy.activeServer != null
                      ? Colors.greenAccent
                      : Colors.grey,
                ),
                title: const Text('اتصال هوشمند'),
                subtitle: Text(
                  proxy.isConnecting
                      ? 'در حال جستجوی بهترین سرور...'
                      : proxy.activeServer != null
                          ? 'متصل به ${proxy.activeServer!.name} — ${proxy.activeServer!.lastPingMs}ms'
                          : proxy.lastError?.message ?? 'در حال حاضر متصل نیست',
                  style: TextStyle(
                    color: !proxy.isConnecting &&
                            proxy.activeServer == null &&
                            proxy.lastError != null
                        ? Colors.redAccent
                        : null,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => proxy.autoConnectBest(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'سرورهای موجود (بر اساس پینگ)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...proxy.servers
                .toList()
                .also((list) => list.sort((a, b) =>
                    (a.lastPingMs ?? 999999).compareTo(b.lastPingMs ?? 999999)))
                .map((server) => Card(
                      child: ListTile(
                        leading: Icon(
                          server.isReachable
                              ? Icons.check_circle
                              : Icons.error_outline,
                          color: server.isReachable
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                        title: Text(server.name),
                        subtitle: Text(
                          server.isReachable || server.lastPingError == null
                              ? '${server.country} • ${server.protocol}'
                              : '${server.country} • ${server.protocol} — ${server.lastPingError}',
                        ),
                        trailing: Text(
                          server.lastPingMs != null
                              ? '${server.lastPingMs}ms'
                              : '—',
                        ),
                        selected: proxy.activeServer?.id == server.id,
                      ),
                    )),
            const SizedBox(height: 16),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'برنامه به‌صورت خودکار و مداوم پینگ سرورها را می‌سنجد '
                  'و بدون نیاز به تنظیم دستی، به بهترین سرور وصل می‌شود.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

extension _Also<T> on T {
  T also(void Function(T) block) {
    block(this);
    return this;
  }
}
