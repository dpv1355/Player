import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/proxy_server.dart';

/// این سرویس به‌صورت خودکار و دوره‌ای پینگ همه سرورهای موجود در
/// [servers] را می‌سنجد و بهترین (کم‌ترین تأخیر + پایدار) را انتخاب
/// و متصل می‌کند. کاربر نیازی به تنظیم دستی ندارد.
///
/// ⚠️ منبع لیست سرورها [servers] باید از یک بک‌اند قابل‌اعتماد
/// (سرورهای خودتان یا یک سرویس تجاری معتبر) پر شود؛ این سرویس
/// خودش هیچ سروری را از اینترنت عمومی جمع‌آوری نمی‌کند.
class ProxyService extends ChangeNotifier {
  final List<ProxyServer> servers;
  ProxyServer? _activeServer;
  Timer? _healthCheckTimer;
  bool _isConnecting = false;

  ProxyService({required this.servers});

  ProxyServer? get activeServer => _activeServer;
  bool get isConnecting => _isConnecting;

  /// تست اولیه + اتصال به بهترین سرور، و شروع مانیتورینگ دوره‌ای
  Future<void> autoConnectBest({
    Duration recheckInterval = const Duration(minutes: 5),
  }) async {
    await _rankAndConnect();
    _healthCheckTimer?.cancel();
    _healthCheckTimer = Timer.periodic(recheckInterval, (_) async {
      // اگر سرور فعلی افت کیفیت پیدا کرد یا سرور بهتری پیدا شد، سوییچ کن
      await _rankAndConnect();
    });
  }

  Future<void> _rankAndConnect() async {
    _isConnecting = true;
    notifyListeners();

    await _pingAllServers();

    final reachable = servers.where((s) => s.isReachable).toList()
      ..sort((a, b) => (a.lastPingMs ?? 999999).compareTo(b.lastPingMs ?? 999999));

    if (reachable.isNotEmpty) {
      final best = reachable.first;
      // فقط در صورتی سوییچ کن که سرور فعلی موجود نیست یا بهتر از فعلی است
      if (_activeServer == null ||
          _activeServer!.id != best.id &&
              (best.lastPingMs ?? 999999) <
                  ((_activeServer!.lastPingMs ?? 999999) - 30)) {
        _activeServer = best;
        await _connectTo(best);
      }
    }

    _isConnecting = false;
    notifyListeners();
  }

  /// اندازه‌گیری پینگ TCP به هر سرور (موازی)
  Future<void> _pingAllServers() async {
    await Future.wait(servers.map((server) async {
      final sw = Stopwatch()..start();
      try {
        final socket = await Socket.connect(
          server.host,
          server.port,
          timeout: const Duration(seconds: 3),
        );
        sw.stop();
        server.lastPingMs = sw.elapsedMilliseconds;
        server.isReachable = true;
        socket.destroy();
      } catch (_) {
        server.isReachable = false;
        server.lastPingMs = null;
      }
    }));
  }

  /// برقراری اتصال واقعی (VPN/پروکسی) به سرور انتخابی.
  /// پیاده‌سازی واقعی این متد باید با یک SDK پروکسی مثل
  /// v2ray-core یا Outline SDK انجام شود (بسته به پروتکل انتخابی تیم شما).
  Future<void> _connectTo(ProxyServer server) async {
    // TODO: اتصال واقعی از طریق SDK پروکسی مورد نظر (مثلاً Xray/V2Ray)
    debugPrint('در حال اتصال به سرور ${server.name} (${server.host})...');
  }

  Future<void> disconnect() async {
    _healthCheckTimer?.cancel();
    _activeServer = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _healthCheckTimer?.cancel();
    super.dispose();
  }
}
