import '../utils/safe_url.dart';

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

  /// ساخت مدل از داده‌ای که از بک‌اند می‌آید. میزبان/پورت/پروتکل
  /// اعتبارسنجی می‌شوند تا داده‌ی دستکاری‌شده باعث اتصال به مقصد
  /// ناخواسته نشود.
  factory ProxyServer.fromMap(Map<String, dynamic> map) {
    final host = map['host']?.toString() ?? '';
    final port = map['port'] is int
        ? map['port'] as int
        : int.tryParse(map['port']?.toString() ?? '') ?? -1;
    final protocol = map['protocol']?.toString().toLowerCase() ?? '';

    if (!isValidHost(host)) {
      throw FormatException('میزبان سرور نامعتبر است', host);
    }
    if (!isValidPort(port)) {
      throw FormatException('پورت سرور نامعتبر است', '$port');
    }
    if (!supportedProtocols.contains(protocol)) {
      throw FormatException('پروتکل پشتیبانی نمی‌شود', protocol);
    }

    return ProxyServer(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      host: host,
      port: port,
      protocol: protocol,
      country: map['country']?.toString() ?? '',
    );
  }

  static const Set<String> supportedProtocols = {
    'vmess',
    'vless',
    'shadowsocks',
    'trojan',
  };
}
