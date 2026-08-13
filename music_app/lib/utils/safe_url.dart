/// اعتبارسنجی آدرس‌هایی که از پاسخ سرویس‌های بیرونی می‌آیند.
///
/// فقط آدرس‌های `https` پذیرفته می‌شوند تا داده‌ای از طریق اتصال
/// رمزنگاری‌نشده یا اسکیمای غیرمنتظره (مثل `file:` یا `javascript:`)
/// بارگذاری نشود.
String? safeHttpsUrl(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;
  if (uri.scheme.toLowerCase() != 'https') return null;
  if (uri.host.isEmpty) return null;

  return uri.toString();
}

/// اعتبارسنجی نام میزبان یا IP یک سرور پروکسی.
bool isValidHost(String host) {
  final trimmed = host.trim();
  if (trimmed.isEmpty || trimmed.length > 253) return false;
  if (trimmed != host) return false;
  return RegExp(r'^[A-Za-z0-9._:\-\[\]]+$').hasMatch(trimmed);
}

/// اعتبارسنجی شماره پورت.
bool isValidPort(int port) => port > 0 && port <= 65535;
