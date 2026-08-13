import 'package:flutter/foundation.dart';

/// خطاهای قابل نمایش به کاربر. هر خطا یک پیام فارسی برای UI دارد و
/// در صورت وجود، خطای اصلی ([cause]) را برای لاگ/دیباگ نگه می‌دارد.
class AppException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? causeStackTrace;

  const AppException(this.message, {this.cause, this.causeStackTrace});

  @override
  String toString() =>
      'AppException: $message${cause == null ? '' : ' (cause: $cause)'}';
}

/// مشکل در دسترسی به شبکه (قطع بودن اینترنت، تایم‌اوت، DNS و ...).
class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.cause,
    super.causeStackTrace,
  });
}

/// پاسخ خطا یا نامعتبر از سرویس بیرونی.
class ApiException extends AppException {
  final int? statusCode;

  const ApiException(
    super.message, {
    this.statusCode,
    super.cause,
    super.causeStackTrace,
  });

  @override
  String toString() =>
      'ApiException($statusCode): $message${cause == null ? '' : ' (cause: $cause)'}';
}

/// تنظیمات ناقص برنامه (مثلاً جایگزین نشدن کلید API).
class ConfigurationException extends AppException {
  const ConfigurationException(
    super.message, {
    super.cause,
    super.causeStackTrace,
  });
}

/// خطای خواندن/نوشتن در پایگاه داده محلی.
class StorageException extends AppException {
  const StorageException(
    super.message, {
    super.cause,
    super.causeStackTrace,
  });
}

/// پیام مناسب نمایش به کاربر برای هر خطایی.
String userMessageFor(Object error) => error is AppException
    ? error.message
    : 'خطای پیش‌بینی‌نشده رخ داد. دوباره تلاش کنید.';

/// لاگ کردن خطا همراه با محل وقوع آن. جای `catch (_) {}`های خالی
/// استفاده می‌شود تا هیچ خطایی بی‌صدا از بین نرود.
void logError(String context, Object error, [StackTrace? stackTrace]) {
  final cause = error is AppException ? error.cause : null;
  final trace =
      stackTrace ?? (error is AppException ? error.causeStackTrace : null);
  debugPrint('[$context] $error${cause == null ? '' : '\ncause: $cause'}');
  if (trace != null) {
    debugPrintStack(stackTrace: trace, label: context);
  }
}
