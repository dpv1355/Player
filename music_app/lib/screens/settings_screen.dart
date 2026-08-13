import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/proxy_server.dart';
import '../services/proxy_service.dart';
import '../utils/connection_status.dart';
import '../widgets/card_list_tile.dart';

/// تنظیمات — کاربر هیچ پروکسی‌ای را دستی وارد نمی‌کند؛
/// فقط وضعیت اتصال خودکار و لیست سرورهای شناخته‌شده را می‌بیند.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProxyService>(
      builder: (context, proxy, _) {
        final status = ConnectionStatus.of(proxy);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CardListTile(
              margin: null,
              leading: Icon(status.icon, color: status.color),
              title: const Text('اتصال هوشمند'),
              subtitle: Text(status.detailLabel),
              trailing: IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => proxy.autoConnectBest(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'سرورهای موجود (بر اساس پینگ)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...ProxyServer.sortedByPing(proxy.servers).map(
              (server) => CardListTile(
                margin: null,
                leading: Icon(
                  server.isReachable ? Icons.check_circle : Icons.error_outline,
                  color: server.isReachable
                      ? Colors.greenAccent
                      : Colors.redAccent,
                ),
                title: Text(server.name),
                subtitle: Text('${server.country} • ${server.protocol}'),
                trailing: Text(server.pingLabel()),
                selected: proxy.activeServer?.id == server.id,
              ),
            ),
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
