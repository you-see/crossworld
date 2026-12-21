/// تنظیمات و ثابت‌های بازی؛ همه‌ی اعداد تعادل بازی اینجاست.
class Config {
  /// برای تست: همه‌ی مرحله‌ها و کشورها باز باشند.
  static const bool unlockAll = false;

  /// نمایش کادر خالی «محل تبلیغ» تا وقتی شبکه‌ی تبلیغاتی واقعی وصل نشده.
  static const bool showAdPlaceholders = true;

  static const int startCoins = 100;
  static const int startHintLetters = 2;
  static const int startHintWords = 1;

  static const int hintLetterCost = 15;
  static const int hintWordCost = 40;
  static const int rewardedAdCoins = 30;

  /// بسته‌های فروشگاه (با سکه)
  static const int packLettersCount = 5;
  static const int packLettersCost = 60;
  static const int packWordsCount = 3;
  static const int packWordsCost = 100;

  /// تعداد حرف مزاحم در دایره، به ترتیب مرحله‌ی ۱ تا ۵
  static const List<int> decoysPerStage = [0, 1, 1, 2, 2];
  static const int maxWheelLetters = 9;

  /// پاداش سکه و امتیاز به ازای مدال: هیچ، برنز، نقره، طلا
  static const List<int> medalCoins = [0, 15, 30, 50];
  static const List<int> medalPoints = [0, 100, 200, 300];

  /// جایزه‌ی روزانه (روز ۱ تا ۷ پشت سر هم)
  static const List<int> dailyRewards = [20, 30, 40, 50, 60, 80, 100];

  /// هر چند مرحله‌ی کامل‌شده یک بار تبلیغ تمام‌صفحه (وقتی شبکه وصل شد)
  static const int interstitialEveryNStages = 3;

  static const List<String> stageDifficulty = [
    'خیلی آسان', 'آسان', 'متوسط', 'سخت', 'خیلی سخت'
  ];
}
