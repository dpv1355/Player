import 'dart:convert';
import 'package:http/http.dart' as http;

/// کلاینت مشترک برای فراخوانی APIهای JSON (Musixmatch، YouTube و ...)
class ApiClient {
  /// ساخت URI با انکد کردن خودکار پارامترها
  static Uri buildUri(String baseUrl, Map<String, String> queryParameters) {
    return Uri.parse(baseUrl).replace(queryParameters: queryParameters);
  }

  /// درخواست GET و برگرداندن بدنه‌ی JSON دیکد شده.
  ///
  /// اگر پاسخ موفق نبود: در صورت مقدار داشتن [errorMessage] استثنا پرتاب
  /// می‌شود، در غیر این صورت `null` برگردانده می‌شود.
  static Future<dynamic> getJson(
    Uri uri, {
    String? errorMessage,
  }) async {
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      if (errorMessage != null) {
        throw Exception(errorMessage);
      }
      return null;
    }
    return jsonDecode(response.body);
  }
}
