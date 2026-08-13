import 'app_exception.dart';

/// خواندن یک فیلد رشته‌ای الزامی. اگر فیلد نبود یا نوعش اشتباه بود،
/// خطای واضح با نام فیلد و منبع داده پرتاب می‌شود (به‌جای cast خطای مبهم).
String requiredString(Map<String, dynamic> map, String key, String source) {
  final value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw StorageException(
    'داده ذخیره‌شده ناقص است و خوانده نشد.',
    cause: FormatException('$source: فیلد «$key» نامعتبر است (${value ?? 'null'})'),
  );
}

/// خواندن فیلد رشته‌ای اختیاری؛ مقدارهای با نوع اشتباه به null تبدیل می‌شوند.
String? optionalString(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is String ? value : null;
}

/// خواندن یک فیلد عددی الزامی (اعداد ذخیره‌شده در sqlite ممکن است رشته باشند).
int requiredInt(Map<String, dynamic> map, String key, String source) {
  final value = map[key];
  if (value is int) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw StorageException(
    'داده ذخیره‌شده ناقص است و خوانده نشد.',
    cause: FormatException('$source: فیلد «$key» عدد نیست (${value ?? 'null'})'),
  );
}
