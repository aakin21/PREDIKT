// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PREDIKT';

  @override
  String get homeTitle => 'Featured';

  @override
  String get betYes => 'Yes';

  @override
  String get betNo => 'No';

  @override
  String coinBalance(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Coins';
  }

  @override
  String streakDays(int days) {
    return '$days-Day Streak';
  }

  @override
  String adsLeft(int count) {
    return '$count/5 ads left today';
  }

  @override
  String get proposalHint => 'What would you like to predict? (min 10 chars)';

  @override
  String get marketTab => 'Market';

  @override
  String get sellShares => 'Sell My Shares';

  @override
  String get buyShares => 'Buy';

  @override
  String get cancelOrder => 'Cancel';

  @override
  String get askPrice => 'Ask Price';

  @override
  String get availableShares => 'Available Shares';

  @override
  String get sharesInOrders => 'In Orders';

  @override
  String get estimatedRevenue => 'Estimated Revenue';

  @override
  String get orderCreated => 'Order created!';

  @override
  String get orderCancelled => 'Order cancelled.';

  @override
  String tradeSummary(num shares, num price) {
    final intl.NumberFormat sharesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String sharesString = sharesNumberFormat.format(shares);
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$sharesString shares sold at $priceString coins each';
  }

  @override
  String get dailyBonus => 'Daily Bonus';

  @override
  String get watchAd => 'Watch Ad';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get resultsWaiting => 'Awaiting result';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get logout => 'Log Out';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get deleteAccount => 'Delete Account';
}
