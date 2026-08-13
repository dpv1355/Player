import 'package:flutter/material.dart';
import '../services/proxy_service.dart';

/// نمایش یکدست وضعیت اتصال خودکار (رنگ، آیکن و متن) برای همه صفحات
class ConnectionStatus {
  final Color color;
  final IconData icon;

  /// متن کوتاه برای نشان‌گر بالای صفحه
  final String compactLabel;

  /// متن کامل برای صفحه تنظیمات
  final String detailLabel;

  const ConnectionStatus({
    required this.color,
    required this.icon,
    required this.compactLabel,
    required this.detailLabel,
  });

  factory ConnectionStatus.of(ProxyService proxy) {
    if (proxy.isConnecting) {
      return const ConnectionStatus(
        color: Colors.orange,
        icon: Icons.shield_outlined,
        compactLabel: 'در حال یافتن بهترین سرور...',
        detailLabel: 'در حال یافتن بهترین سرور...',
      );
    }

    final server = proxy.activeServer;
    if (server == null) {
      return const ConnectionStatus(
        color: Colors.redAccent,
        icon: Icons.shield_outlined,
        compactLabel: 'متصل نیست',
        detailLabel: 'در حال حاضر متصل نیست',
      );
    }

    final ping = server.pingLabel(unknown: '--ms');
    return ConnectionStatus(
      color: Colors.greenAccent,
      icon: Icons.shield_moon,
      compactLabel: '${server.name} • $ping',
      detailLabel: 'متصل به ${server.name} — $ping',
    );
  }
}
