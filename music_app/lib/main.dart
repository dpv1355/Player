import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/proxy_server.dart';
import 'services/proxy_service.dart';
import 'screens/home_screen.dart';
import 'utils/app_exception.dart';

void main() {
  // خطاهای فریم‌ورک و خطاهای async بیرون از درخت ویجت‌ها لاگ می‌شوند
  // تا در نسخه release بی‌صدا از بین نروند.
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        logError('FlutterError', details.exception, details.stack);
      };
      runApp(const ProMusicApp());
    },
    (error, stackTrace) => logError('UncaughtAsyncError', error, stackTrace),
  );
}

class ProMusicApp extends StatelessWidget {
  const ProMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // لیست سرورهای پروکسی معتبر (باید از بک‌اند خودتان یا سرویس تجاری پر شود)
        // autoConnectBest خودش خطاها را در ProxyService.lastError ثبت
        // می‌کند؛ اینجا Future رها نمی‌شود تا خطای unhandled نسازد.
        ChangeNotifierProvider(
          create: (_) {
            final service = ProxyService(servers: _placeholderServers());
            unawaited(service.autoConnectBest());
            return service;
          },
        ),
      ],
      child: MaterialApp(
        title: 'موزیک پلیر حرفه‌ای',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
        theme: _buildDarkTheme(),
        builder: (context, child) {
          // راست‌چین کردن کل اپ برای فارسی
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
        home: const HomeScreen(),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    final baseTextTheme = GoogleFonts.vazirmatnTextTheme(
      ThemeData.dark().textTheme,
    );
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0E0E12),
      primaryColor: const Color(0xFF6C5CE7),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF6C5CE7),
        secondary: Color(0xFF00D4B5),
        surface: Color(0xFF1A1A22),
      ),
      textTheme: baseTextTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1A1A22),
        selectedItemColor: Color(0xFF6C5CE7),
        unselectedItemColor: Colors.grey,
      ),
    );
  }

  /// ⚠️ جایگزین کنید: این لیست باید از یک منبع قابل‌اعتماد
  /// (سرور خودتان یا API یک سرویس تجاری VPN) خوانده شود.
  List<ProxyServer> _placeholderServers() {
    return [
      ProxyServer(
        id: 'srv1',
        name: 'سرور آلمان',
        host: 'PLACEHOLDER_HOST_1',
        port: 443,
        protocol: 'vless',
        country: 'DE',
      ),
      ProxyServer(
        id: 'srv2',
        name: 'سرور هلند',
        host: 'PLACEHOLDER_HOST_2',
        port: 443,
        protocol: 'vmess',
        country: 'NL',
      ),
      ProxyServer(
        id: 'srv3',
        name: 'سرور فرانسه',
        host: 'PLACEHOLDER_HOST_3',
        port: 443,
        protocol: 'trojan',
        country: 'FR',
      ),
    ];
  }
}
