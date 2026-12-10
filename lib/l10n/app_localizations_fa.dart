// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'آب‌وهوا';

  @override
  String get addCity => 'افزودن شهر';

  @override
  String get settings => 'تنظیمات';

  @override
  String get temperatureUnit => 'واحد دما';

  @override
  String get language => 'زبان';

  @override
  String get noCities =>
      'هنوز شهری ندارید. برای دیدن وضع هوا یک شهر اضافه کنید.';

  @override
  String get tryAgain => 'تلاش دوباره';

  @override
  String cityRemoved(String city) {
    return '$city حذف شد';
  }

  @override
  String get undo => 'بازگردانی';

  @override
  String get searchHint => 'نام شهر را جستجو کنید';

  @override
  String get noCityFound => 'شهری پیدا نشد.';

  @override
  String get useMyLocation => 'استفاده از موقعیت فعلی من';

  @override
  String get feelsLike => 'دمای احساسی';

  @override
  String get humidity => 'رطوبت';

  @override
  String get wind => 'باد';

  @override
  String get pressure => 'فشار هوا';

  @override
  String get visibility => 'دید افقی';

  @override
  String get airQuality => 'کیفیت هوا';

  @override
  String get sunrise => 'طلوع';

  @override
  String get sunset => 'غروب';

  @override
  String get next24Hours => '۲۴ ساعت آینده';

  @override
  String get dailyForecast => 'پیش‌بینی روزانه';

  @override
  String get today => 'امروز';

  @override
  String updatedAt(String time) {
    return 'به‌روزرسانی: $time';
  }

  @override
  String kilometresPerHour(String value) {
    return '$value کیلومتر/ساعت';
  }

  @override
  String hectopascals(String value) {
    return '$value هکتوپاسکال';
  }

  @override
  String kilometres(String value) {
    return '$value کیلومتر';
  }

  @override
  String percent(String value) {
    return '$value٪';
  }

  @override
  String get airGood => 'پاک';

  @override
  String get airFair => 'قابل قبول';

  @override
  String get airModerate => 'متوسط';

  @override
  String get airPoor => 'ناسالم';

  @override
  String get airVeryPoor => 'بسیار ناسالم';

  @override
  String get errorOffline => 'اتصال اینترنت را بررسی کنید.';

  @override
  String get errorTimeout => 'پاسخی در زمان مناسب نرسید.';

  @override
  String get errorServer => 'سرویس هواشناسی پاسخ نمی‌دهد.';

  @override
  String get errorUnexpected => 'مشکلی پیش آمد.';

  @override
  String get errorLocationDisabled => 'موقعیت‌یابی دستگاه خاموش است.';

  @override
  String get errorLocationDenied => 'اجازهٔ دسترسی به موقعیت داده نشد.';

  @override
  String get conditionClear => 'آسمان صاف';

  @override
  String get conditionMainlyClear => 'بیشتر صاف';

  @override
  String get conditionPartlyCloudy => 'نیمه‌ابری';

  @override
  String get conditionOvercast => 'ابری';

  @override
  String get conditionFog => 'مه';

  @override
  String get conditionDrizzle => 'نم‌نم باران';

  @override
  String get conditionRain => 'بارانی';

  @override
  String get conditionShowers => 'رگبار';

  @override
  String get conditionSnow => 'برفی';

  @override
  String get conditionStorm => 'رعدوبرق';

  @override
  String get uvIndex => 'شاخص UV';

  @override
  String get errorRateLimited =>
      'درخواست‌ها زیاد شد. یک دقیقهٔ دیگر دوباره تلاش کنید.';

  @override
  String get dataAttribution => 'داده‌های هواشناسی از Open-Meteo.com';

  @override
  String get popularCities => 'شهرهای پرطرفدار';

  @override
  String get recentSearches => 'جستجوهای اخیر';

  @override
  String get clear => 'پاک کردن';

  @override
  String get added => 'اضافه شده';
}
