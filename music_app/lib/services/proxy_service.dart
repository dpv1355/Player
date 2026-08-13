import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/proxy_server.dart';
import '../utils/app_exception.dart';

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
  AppException? _lastError;

  ProxyService({required this.servers});

  ProxyServer? get activeServer => _activeServer;
  bool get isConnecting => _isConnecting;

  /// آخرین خطای اتصال/تست سرورها برای نمایش در UI (null یعنی خطایی نیست).
  AppException? get lastError => _lastError;

  /// تست اولیه + اتصال به بهترین سرور، و شروع مانیتورینگ دوره‌ای.
  ///
  /// خطاها پرتاب نمی‌شوند (این متد از سازنده Provider و تایمر هم صدا زده
  /// می‌شود) بلکه در [lastError] ثبت و به شنونده‌ها اطلاع داده می‌شوند.
  Future<void> autoConnectBest({
    Duration recheckInterval = const Duration(minutes: 5),
  }) async {
    await _rankAndConnect();
    _healthCheckTimer?.cancel();
    _healthCheckTimer = Timer.periodic(recheckInterval, (_) async {
      // اگر سرور فعلی افت کیفیت پیدا کرد یا سرور بهتری پیدا شد، سوییچ کن.
      // _rankAndConnect همه خطاها را می‌گیرد و در lastError ثبت می‌کند،
      // پس این callback خطای unhandled تولید نمی‌کند.
      await _rankAndConnect();
    });
  }

  Future<void> _rankAndConnect() async {
    _isConnecting = true;
    _lastError = null;
    notifyListeners();

    try {
      await _pingAllServers();

      final reachable = servers.where((s) => s.isReachable).toList()
        ..sort((a, b) =>
            (a.lastPingMs ?? 999999).compareTo(b.lastPingMs ?? 999999));

      if (reachable.isEmpty) {
        throw NetworkException(
          servers.isEmpty
              ? 'هیچ سروری تنظیم نشده است.'
              : 'هیچ‌کدام از سرورها در دسترس نیستند.',
          cause: StateError(_pingFailureSummary()),
        );
      }

      final best = reachable.first;
      // فقط در صورتی سوییچ کن که سرور فعلی موجود نیست یا بهتر از فعلی است
      if (_activeServer == null ||
          _activeServer!.id != best.id &&
              (best.lastPingMs ?? 999999) <
                  ((_activeServer!.lastPingMs ?? 999999) - 30)) {
        _activeServer = best;
        await _connectTo(best);
      }
    } on AppException catch (e, st) {
      _lastError = e;
      logError('ProxyService._rankAndConnect', e, st);
    } catch (e, st) {
      _lastError = AppException(
        'اتصال به سرور ممکن نشد.',
        cause: e,
        causeStackTrace: st,
      );
      logError('ProxyService._rankAndConnect', e, st);
    } finally {
      // بدون finally، یک خطا باعث می‌شد isConnecting برای همیشه true بماند.
      _isConnecting = false;
      notifyListeners();
    }
  }

  /// اندازه‌گیری پینگ TCP به هر سرور (موازی). خطای هر سرور روی خودش
  /// ([ProxyServer.lastPingError]) ثبت و لاگ می‌شود تا بی‌صدا گم نشود.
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
        server.lastPingError = null;
        socket.destroy();
      } catch (e, st) {
        server.isReachable = false;
        server.lastPingMs = null;
        server.lastPingError = e is SocketException
            ? (e.osError?.message ?? e.message)
            : e.toString();
        logError('ProxyService.ping(${server.name})', e, st);
      }
    }));
  }

  String _pingFailureSummary() => servers
      .map((s) => '${s.host}:${s.port} → ${s.lastPingError ?? 'unknown'}')
      .join('; ');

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
    _lastError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _healthCheckTimer?.cancel();
    super.dispose();
  }
}
