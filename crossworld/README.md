# کراس‌ورلد (Crossworld)

بازی جدول متقاطع با تم کشورهای جهان، ساخته‌شده با Flutter.

## راه‌اندازی (یک بار)

```
flutter create --platforms=android crossworld_app
```
بعد این‌ها را از این پروژه داخل `crossworld_app` کپی کنید (جایگزین فایل‌های موجود):

- پوشه‌ی `lib/`  (کل پوشه)
- پوشه‌ی `assets/`
- فایل `pubspec.yaml`
- پوشه‌ی `tools/` (اختیاری، ابزار ساخت مرحله)

سپس:

```
cd crossworld_app
rm test/widget_test.dart      # تست پیش‌فرض با این پروژه سازگار نیست
flutter pub get
flutter run                   # با گوشی واقعی متصل
```
نیازمند Flutter نسخه‌ی ۳.۲۷ یا جدیدتر.

## ساختار

```
lib/
  main.dart                 ورودی برنامه
  core/                     config.dart (همه‌ی اعداد تعادل بازی) ، theme.dart
  models/models.dart        Country, Stage, WordEntry
  services/                 app_state (سکه/امتیاز/مدال/ذخیره) ، data_repository ،
                            sound_service ، ad_service (تبلیغات) ، locator
  game/game_controller.dart منطق یک مرحله
  widgets/                  crossword_grid ، letter_wheel ، common
  screens/                  splash, home, countries, stages, game, shop, passport, settings
assets/
  data/countries.json       اطلاعات کشورها (با iso3 و has_map اضافه شده)
  data/levels.json          مرحله‌ها (فعلاً فقط نمونه‌ی ایران)
  maps/ISO3.webp            نقشه‌ی کشورها
  sounds/ fonts/
tools/crossword_tools.py    ساخت مرحله از قالب+کلمه‌ها
```

## اضافه کردن مرحله

ساختار `assets/data/levels.json`:

```json
{ "countries": { "TUR": {
    "fun_fact": "حقیقت جالب کشور (در پایان مرحله‌ی ۵ نمایش داده می‌شود)",
    "stages": [
      { "name": "خصیصه‌ی مرحله‌ی ۱",
        "grid": ["...X.", "..X.."],
        "words": [ {"w":"کلمه","c":"توضیح","r":0,"col":0,"d":"h"} ] }
    ] } } }
```
- `r` ردیف و `col` ستون شروع کلمه (ستون ۰ سمت **راست** است). `d`: ‏`h` افقی ، `v` عمودی.
- کلید کشور همان `iso3` در `countries.json` است. کشورها به ترتیب فایل `countries.json` باز می‌شوند.
- هر کشور ۵ مرحله دارد (تعداد مرحله‌ها قابل تغییر است).

### ساخت خودکار از قالب (روش شما)
فایل `template.txt` (قالب) و `words.txt` (هر خط `کلمه|توضیح`):
```
python tools/crossword_tools.py solve template.txt words.txt --out stage.json
```
یا فقط از روی کلمه‌ها یک جدول بسازد:
```
python tools/crossword_tools.py generate words.txt --count 10 --out stage.json
```
خروجی را داخل `stages` کشور مربوطه در `levels.json` بگذارید.

## تبلیغات
همه‌ی تبلیغات از طریق `lib/services/ad_service.dart` رد می‌شود. جایگاه‌ها:
`homeBanner` ، `countriesBanner` ، `gameBanner` (بنر) ، `hintRewarded` و `shopRewarded` (تشویقی) ،
`stageEndInterstitial` (تمام‌صفحه هر N مرحله).
برای وصل کردن شبکه‌ی واقعی یک کلاس جدید که `AdService` را پیاده می‌کند بنویسید و در `main.dart`
مقدار `adService` را عوض کنید؛ جای دیگری تغییر نمی‌خواهد.
کادرهای «محل تبلیغ» را با `Config.showAdPlaceholders = false` خاموش کنید.

## قوانین بازی
- مدال طلا: بدون راهنما و حداکثر ۲ اشتباه ؛ نقره: حداکثر ۲ امتیاز راهنما و ۶ اشتباه ؛ وگرنه برنز.
- حرف مزاحم: مرحله‌ی ۱ هیچ ، ۲ و ۳ یک حرف ، ۴ و ۵ دو حرف (در `Config.decoysPerStage`).
- پاداش سکه و امتیاز فقط وقتی مدال بهتر شود داده می‌شود (جلوگیری از تکرار برای سکه).
