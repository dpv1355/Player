import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/proxy_server.dart';

/// اندازه‌گیری پینگ یک سرور. خروجی میلی‌ثانیه، و null یعنی در دسترس نیست.
typedef PingProbe = Future<int?> Function(ProxyServer server);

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

  /// روش اندازه‌گیری پینگ؛ پیش‌فرض اتصال TCP واقعی است و در تست‌ها
  /// می‌توان آن را با یک تابع ساختگی جایگزین کرد.
  final PingProbe _pingProbe;

  ProxyService({required this.servers, PingProbe? pingProbe})
      : _pingProbe = pingProbe ?? _tcpPing;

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

  /// اندازه‌گیری پینگ همه سرورها (موازی)
  Future<void> _pingAllServers() async {
    await Future.wait(servers.map((server) async {
      final ping = await _pingProbe(server);
      server.lastPingMs = ping;
      server.isReachable = ping != null;
    }));
  }

  /// اندازه‌گیری پینگ با اتصال TCP به سرور
  static Future<int?> _tcpPing(ProxyServer server) async {
    final sw = Stopwatch()..start();
    try {
      final socket = await Socket.connect(
        server.host,
        server.port,
        timeout: const Duration(seconds: 3),
      );
      sw.stop();
      socket.destroy();
      return sw.elapsedMilliseconds;
    } catch (_) {
      return null;
    }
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
