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

  /// مقدار پینگ فرضی برای سرورهای تست‌نشده/غیرقابل‌دسترس (برای مرتب‌سازی)
  static const int unknownPingMs = 999999;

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

  /// پینگ برای مقایسه/مرتب‌سازی؛ سرور تست‌نشده بدترین مقدار را می‌گیرد.
  int get pingForSort => lastPingMs ?? unknownPingMs;

  /// نمایش پینگ برای UI، مثلاً `120ms`
  String pingLabel({String unknown = '—'}) =>
      lastPingMs != null ? '${lastPingMs}ms' : unknown;

  /// مقایسه دو سرور بر اساس پینگ (کم‌ترین پینگ اول)
  static int compareByPing(ProxyServer a, ProxyServer b) =>
      a.pingForSort.compareTo(b.pingForSort);

  /// کپی مرتب‌شده‌ی لیست سرورها بر اساس پینگ
  static List<ProxyServer> sortedByPing(Iterable<ProxyServer> servers) =>
      servers.toList()..sort(compareByPing);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'protocol': protocol,
        'country': country,
      };

  factory ProxyServer.fromMap(Map<String, dynamic> map) => ProxyServer(
        id: map['id'],
        name: map['name'],
        host: map['host'],
        port: map['port'],
        protocol: map['protocol'],
        country: map['country'],
      );
}
