// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'PREDIKT';

  @override
  String get homeTitle => 'Öne Çıkanlar';

  @override
  String get betYes => 'Evet';

  @override
  String get betNo => 'Hayır';

  @override
  String coinBalance(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Coin';
  }

  @override
  String streakDays(int days) {
    return '$days Günlük Seri';
  }

  @override
  String adsLeft(int count) {
    return 'Bugün $count/5 reklam kaldı';
  }

  @override
  String get proposalHint => 'Ne tahmin etmek istersin? (min 10 karakter)';

  @override
  String get marketTab => 'Piyasa';

  @override
  String get sellShares => 'Share\'lerimi Sat';

  @override
  String get buyShares => 'Satın Al';

  @override
  String get cancelOrder => 'İptal Et';

  @override
  String get askPrice => 'Satış Fiyatı';

  @override
  String get availableShares => 'Satılabilir Share';

  @override
  String get sharesInOrders => 'Satışta';

  @override
  String get estimatedRevenue => 'Tahmini Gelir';

  @override
  String get orderCreated => 'Order oluşturuldu!';

  @override
  String get orderCancelled => 'Order iptal edildi.';

  @override
  String tradeSummary(num shares, num price) {
    final intl.NumberFormat sharesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String sharesString = sharesNumberFormat.format(shares);
    final intl.NumberFormat priceNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String priceString = priceNumberFormat.format(price);

    return '$sharesString share $priceString coin\'den satıldı';
  }

  @override
  String get dailyBonus => 'Günlük Bonus';

  @override
  String get watchAd => 'Reklam İzle';

  @override
  String get confirm => 'Onayla';

  @override
  String get cancel => 'İptal';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get error => 'Bir hata oluştu';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get resultsWaiting => 'Sonuç bekleniyor';

  @override
  String get signIn => 'Giriş Yap';

  @override
  String get signUp => 'Kayıt Ol';

  @override
  String get forgotPassword => 'Şifremi Unuttum';

  @override
  String get logout => 'Çıkış Yap';

  @override
  String get settings => 'Ayarlar';

  @override
  String get language => 'Dil';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get deleteAccount => 'Hesabı Sil';
}
