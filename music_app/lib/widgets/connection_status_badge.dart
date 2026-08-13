import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/proxy_service.dart';

/// نمایش وضعیت اتصال خودکار (نام سرور فعلی + پینگ) در بالای صفحه
class ConnectionStatusBadge extends StatelessWidget {
  const ConnectionStatusBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProxyService>(
      builder: (context, proxy, _) {
        final server = proxy.activeServer;
        final connecting = proxy.isConnecting;

        final Color dotColor = connecting
            ? Colors.orange
            : (server != null ? Colors.greenAccent : Colors.redAccent);

        final error = proxy.lastError;

        final String label = connecting
            ? 'در حال یافتن بهترین سرور...'
            : (server != null
                ? '${server.name} • ${server.lastPingMs ?? '--'}ms'
                : (error?.message ?? 'متصل نیست'));

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              // دلیل وصل نبودن نشان داده می‌شود، نه فقط «متصل نیست».
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
