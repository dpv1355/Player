import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/proxy_service.dart';
import '../utils/connection_status.dart';

/// نمایش وضعیت اتصال خودکار (نام سرور فعلی + پینگ) در بالای صفحه
class ConnectionStatusBadge extends StatelessWidget {
  const ConnectionStatusBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProxyService>(
      builder: (context, proxy, _) {
        final status = ConnectionStatus.of(proxy);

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
                  color: status.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(status.compactLabel, style: const TextStyle(fontSize: 11)),
            ],
          ),
        );
      },
    );
  }
}
