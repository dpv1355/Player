import '../utils/map_parsing.dart';

/// مدل یک سرور پروکسی/VPN که برنامه می‌تواند به آن وصل شود.
///
/// نکته امنیتی مهم: این لیست باید فقط شامل سرورهایی باشد که خودتان
/// میزبانی می‌کنید یا از یک سرویس‌دهنده تجاری معتبر (مانند V2Ray/Outline)
/// تهیه کرده‌اید. هرگز از لیست‌های پروکسی رایگان و ناشناس اینترنتی
/// استفاده نکنید؛ چنین سرورهایی می‌توانند ترافیک و اطلاعات ورود کاربر
/// (مثل توکن Spotify) را شنود یا دستکاری کنند.
class ProxyServer {
  final String id;
  final String name;
  final String host;
  final int port;
  final String protocol; // مثلا: vmess, vless, shadowsocks, trojan
  final String country;

  /// آخرین پینگ اندازه‌گیری شده (میلی‌ثانیه). null یعنی هنوز تست نشده.
  int? lastPingMs;
  bool isReachable;

  /// دلیل ناموفق بودن آخرین تست پینگ (null یعنی خطایی رخ نداده).
  String? lastPingError;

  ProxyServer({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.protocol,
    required this.country,
    this.lastPingMs,
    this.isReachable = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'protocol': protocol,
        'country': country,
      };

  factory ProxyServer.fromMap(Map<String, dynamic> map) => ProxyServer(
        id: requiredString(map, 'id', 'ProxyServer'),
        name: requiredString(map, 'name', 'ProxyServer'),
        host: requiredString(map, 'host', 'ProxyServer'),
        port: requiredInt(map, 'port', 'ProxyServer'),
        protocol: requiredString(map, 'protocol', 'ProxyServer'),
        country: requiredString(map, 'country', 'ProxyServer'),
      );
}
