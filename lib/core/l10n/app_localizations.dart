import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'PREDIKT'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öne Çıkanlar'**
  String get homeTitle;

  /// No description provided for @betYes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get betYes;

  /// No description provided for @betNo.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get betNo;

  /// No description provided for @coinBalance.
  ///
  /// In tr, this message translates to:
  /// **'{count} Coin'**
  String coinBalance(int count);

  /// No description provided for @streakDays.
  ///
  /// In tr, this message translates to:
  /// **'{days} Günlük Seri'**
  String streakDays(int days);

  /// No description provided for @adsLeft.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {count}/5 reklam kaldı'**
  String adsLeft(int count);

  /// No description provided for @proposalHint.
  ///
  /// In tr, this message translates to:
  /// **'Ne tahmin etmek istersin? (min 10 karakter)'**
  String get proposalHint;

  /// No description provided for @marketTab.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa'**
  String get marketTab;

  /// No description provided for @sellShares.
  ///
  /// In tr, this message translates to:
  /// **'Share\'lerimi Sat'**
  String get sellShares;

  /// No description provided for @buyShares.
  ///
  /// In tr, this message translates to:
  /// **'Satın Al'**
  String get buyShares;

  /// No description provided for @cancelOrder.
  ///
  /// In tr, this message translates to:
  /// **'İptal Et'**
  String get cancelOrder;

  /// No description provided for @askPrice.
  ///
  /// In tr, this message translates to:
  /// **'Satış Fiyatı'**
  String get askPrice;

  /// No description provided for @availableShares.
  ///
  /// In tr, this message translates to:
  /// **'Satılabilir Share'**
  String get availableShares;

  /// No description provided for @sharesInOrders.
  ///
  /// In tr, this message translates to:
  /// **'Satışta'**
  String get sharesInOrders;

  /// No description provided for @estimatedRevenue.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini Gelir'**
  String get estimatedRevenue;

  /// No description provided for @orderCreated.
  ///
  /// In tr, this message translates to:
  /// **'Order oluşturuldu!'**
  String get orderCreated;

  /// No description provided for @orderCancelled.
  ///
  /// In tr, this message translates to:
  /// **'Order iptal edildi.'**
  String get orderCancelled;

  /// No description provided for @tradeSummary.
  ///
  /// In tr, this message translates to:
  /// **'{shares} share {price} coin\'den satıldı'**
  String tradeSummary(num shares, num price);

  /// No description provided for @dailyBonus.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Bonus'**
  String get dailyBonus;

  /// No description provided for @watchAd.
  ///
  /// In tr, this message translates to:
  /// **'Reklam İzle'**
  String get watchAd;

  /// No description provided for @confirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// No description provided for @loading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get retry;

  /// No description provided for @resultsWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bekleniyor'**
  String get resultsWaiting;

  /// No description provided for @signIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt Ol'**
  String get signUp;

  /// No description provided for @forgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi Unuttum'**
  String get forgotPassword;

  /// No description provided for @logout.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış Yap'**
  String get logout;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @deleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı Sil'**
  String get deleteAccount;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
