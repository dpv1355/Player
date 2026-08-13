# موزیک پلیر حرفه‌ای (Pro Music Player)

اپلیکیشن اندروید/فلاتر با قابلیت‌های:
- تشخیص آهنگ از روی بخشی از شعر (فارسی یا خارجی) از طریق **Musixmatch API**
- نمایش موزیک ویدیوی رسمی (در صورت وجود) از طریق **YouTube Data API**
- ساخت پلی‌لیست با **تگ خودکار نام خواننده** و دسته‌بندی
- **اتصال خودکار به بهترین سرور** (کم‌ترین پینگ) بدون تنظیم دستی کاربر

## راه‌اندازی

```bash
flutter pub get
flutter run \
  --dart-define=MUSIXMATCH_API_KEY=... \
  --dart-define=YOUTUBE_API_KEY=...
```

## کلیدهای API لازم (رایگان)

کلیدها **هرگز داخل کد قرار نمی‌گیرند**؛ در زمان بیلد با `--dart-define`
تزریق می‌شوند و در CI از GitHub Secrets خوانده می‌شوند:

1. `MUSIXMATCH_API_KEY` — از https://developer.musixmatch.com کلید رایگان بگیرید.
2. `YOUTUBE_API_KEY` — از Google Cloud Console سرویس **YouTube Data API v3**
   را فعال و کلید بسازید.

> ⚠️ هر کلیدی که در APK قرار بگیرد قابل استخراج است. کلیدها را در
> Google Cloud/Musixmatch محدود (restrict) کنید و برای نسخه عمومی
> درخواست‌ها را از طریق یک بک‌اند واسط (proxy) بفرستید تا کلید
> روی دستگاه کاربر قرار نگیرد.

## ⚠️ نکته مهم درباره پخش/دانلود آهنگ‌ها

این پروژه عمداً به هیچ سایت دانلود غیررسمی (مثل سایت‌های آهنگ ایرانی رایگان)
متصل نمی‌شود، چون این سایت‌ها معمولاً بدون مجوز ناشر/خواننده فایل توزیع می‌کنند
و استفاده از آن‌ها نقض حق کپی‌رایت محسوب می‌شود.

برای پخش واقعی صدا، گزینه‌های قانونی زیر را جایگزین کنید:
- **Spotify SDK** یا **YouTube Music API** (پخش با اکانت کاربر)
- افزودن فایلی که کاربر خودش به‌صورت قانونی خریداری کرده (`localFilePath` در مدل `Song`)
- سرویس‌های ایرانی دارای API رسمی (مثل Radio Javan، در صورت ارائه API عمومی)

## ⚠️ نکته مهم درباره اتصال خودکار به سرور

فایل `lib/services/proxy_service.dart` فقط **منطق تست پینگ و انتخاب خودکار**
را پیاده‌سازی کرده. لیست سرورها در `main.dart` (`_placeholderServers`) باید
با آدرس سرورهای واقعی جایگزین شود — از سرورهایی که:
- خودتان میزبانی می‌کنید، یا
- از یک سرویس‌دهنده تجاری معتبر (مثل خدمات V2Ray/Outline) تهیه کرده‌اید

**هرگز از لیست پروکسی‌های رایگان و ناشناس در اینترنت استفاده نکنید** — این
سرورها می‌توانند ترافیک کاربر (از جمله رمزهای عبور و توکن‌های ورود) را
شنود یا دستکاری کنند. برای اتصال واقعی VPN/پروکسی، باید یک SDK مثل
`Xray-core` یا `Outline SDK` در متد `_connectTo()` همان فایل پیاده‌سازی شود.

## 📦 گرفتن فایل APK نصبی (بدون نیاز به نصب چیزی روی سیستم شما)

این پروژه یک ورک‌فلوی گیت‌هاب اکشنز آماده دارد (`.github/workflows/build.yml`)
که به‌صورت خودکار APK می‌سازد. مراحل:

1. یک ریپازیتوری جدید در گیت‌هاب بسازید (خصوصی یا عمومی، فرقی ندارد).
2. محتوای این پوشه را در آن push کنید:
   ```bash
   cd music_app
   git init
   git add .
   git commit -m "اولین نسخه"
   git branch -M main
   git remote add origin https://github.com/USERNAME/REPO_NAME.git
   git push -u origin main
   ```
3. وارد تب **Actions** در صفحه ریپازیتوری گیت‌هاب‌تان شوید — ورک‌فلو
   خودکار شروع به اجرا می‌کند (چند دقیقه طول می‌کشد).
4. وقتی اجرا با علامت ✅ سبز تمام شد، روی همان اجرا کلیک کنید و در
   پایین صفحه بخش **Artifacts** را باز کنید — فایل `app-release-apk`
   را دانلود کنید. داخلش `app-release.apk` است؛ همین فایل را روی
   گوشی اندروید منتقل و نصب کنید (نیاز به فعال‌کردن «نصب از منابع ناشناس»
   در تنظیمات گوشی دارید).

می‌توانید هر زمان که خواستید، از تب Actions روی **Run workflow** کلیک
کنید تا یک بیلد جدید بسازید — مثلاً بعد از اینکه کلیدهای API را جایگزین کردید.

> 💡 اگر فایل `android/key.properties` موجود نباشد، APK با کلید دیباگ امضا
> می‌شود که فقط برای تست شخصی مناسب است. برای انتشار واقعی، یک keystore
> اختصاصی بسازید و مقادیر زیر را در `android/key.properties` بگذارید
> (این فایل در `.gitignore` است و نباید commit شود):
>
> ```properties
> storeFile=/absolute/path/to/upload-keystore.jks
> storePassword=...
> keyAlias=upload
> keyPassword=...
> ```
>
> کلیدهای API را هم در **Settings → Secrets and variables → Actions** به‌عنوان
> `MUSIXMATCH_API_KEY` و `YOUTUBE_API_KEY` تعریف کنید.

## ساختار پروژه

```
lib/
  models/       # Song, Playlist, ProxyServer
  services/     # LyricsService, YoutubeService, ProxyService, DatabaseService
  screens/      # HomeScreen, SearchScreen, SongDetailScreen, PlaylistsScreen...
  widgets/      # ConnectionStatusBadge
```
