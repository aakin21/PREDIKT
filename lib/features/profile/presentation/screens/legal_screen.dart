import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';

enum LegalType { privacy, terms }

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.type});
  final LegalType type;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(type == LegalType.privacy
            ? 'Gizlilik Politikası'
            : 'Kullanım Koşulları'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: type == LegalType.privacy
            ? const _PrivacyContent()
            : const _TermsContent(),
      ),
    );
  }
}

class _PrivacyContent extends StatelessWidget {
  const _PrivacyContent();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gizlilik Politikası', style: AppTextStyles.headlineMedium),
        SizedBox(height: AppSpacing.sm),
        Text('Son güncelleme: Mart 2026', style: AppTextStyles.bodyMedium),
        SizedBox(height: AppSpacing.xxl),

        _Section(
          title: '1. Toplanan Veriler',
          body: 'PREDIKT uygulaması yalnızca hizmet sunumu için gerekli verileri toplar:\n\n'
              '• E-posta adresi (kayıt ve kimlik doğrulama)\n'
              '• Kullanıcı adı ve profil bilgileri\n'
              '• Uygulama içi tahmin ve işlem geçmişi\n'
              '• Reklam izleme verileri (yalnızca Google AdMob aracılığıyla)',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '2. Verilerin Kullanımı',
          body: 'Toplanan veriler yalnızca şu amaçlarla kullanılır:\n\n'
              '• Hesap oluşturma ve yönetimi\n'
              '• Uygulama özelliklerinin sunulması\n'
              '• Hizmet kalitesinin iyileştirilmesi\n'
              '• Kullanıcı desteği sağlanması',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '3. Üçüncü Taraf Hizmetler',
          body: 'Uygulama aşağıdaki üçüncü taraf hizmetleri kullanmaktadır:\n\n'
              '• Supabase — veritabanı ve kimlik doğrulama\n'
              '• Google AdMob — ödüllü reklamlar\n'
              '• Sentry — hata izleme\n'
              '• PostHog — anonim kullanım analizi',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '4. Veri Güvenliği',
          body: 'Verileriniz şifrelenmiş bağlantılar (HTTPS/TLS) aracılığıyla iletilir '
              've güvenli sunucularda saklanır. Şifreler hiçbir zaman düz metin olarak '
              'depolanmaz.',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '5. Haklarınız',
          body: 'Hesabınızı ve verilerinizi istediğiniz zaman silebilirsiniz. '
              'Veri talepleri için: predikt@support.com',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '6. Çocukların Gizliliği',
          body: 'Uygulama 13 yaş altı bireylere yönelik değildir ve bu kişilerden '
              'bilerek veri toplanmaz.',
        ),
      ],
    );
  }
}

class _TermsContent extends StatelessWidget {
  const _TermsContent();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kullanım Koşulları', style: AppTextStyles.headlineMedium),
        SizedBox(height: AppSpacing.sm),
        Text('Son güncelleme: Mart 2026', style: AppTextStyles.bodyMedium),
        SizedBox(height: AppSpacing.xxl),

        _Section(
          title: '1. Hizmet Tanımı',
          body: 'PREDIKT, sanal coin kullanan, gerçek para içermeyen bir tahmin '
              'platformudur. Uygulama içinde kazanılan coinlerin gerçek parasal '
              'değeri yoktur ve nakde çevrilemez.',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '2. Hesap Koşulları',
          body: '• Hesap başına yalnızca bir kayıt yapılabilir.\n'
              '• Doğru ve güncel bilgi sağlamak kullanıcının sorumluluğundadır.\n'
              '• Hesap güvenliği kullanıcıya aittir.',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '3. Kabul Edilemez Kullanım',
          body: 'Aşağıdaki davranışlar yasaktır:\n\n'
              '• Uygulamayı kötüye kullanmak veya sistemleri manipüle etmek\n'
              '• Diğer kullanıcılara zarar verecek içerik paylaşmak\n'
              '• Birden fazla hesap oluşturmak\n'
              '• Otomatik araçlarla sistemi aşmaya çalışmak',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '4. İçerik Politikası',
          body: 'Kullanıcılar yorum ve öneri içeriklerinden sorumludur. '
              'Hakaret, nefret söylemi veya yanıltıcı içerik içeren gönderiler '
              'kaldırılır ve hesap askıya alınabilir.',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '5. Sorumluluk Reddi',
          body: 'Uygulama "olduğu gibi" sunulmaktadır. Kesintisiz hizmet garantisi '
              'verilmez. Sanal coin bakiyelerindeki olası kayıplar için sorumluluk '
              'kabul edilmez.',
        ),
        SizedBox(height: AppSpacing.lg),

        _Section(
          title: '6. Değişiklikler',
          body: 'Bu koşullar önceden bildirim yapılmaksızın güncellenebilir. '
              'Uygulamayı kullanmaya devam etmek güncel koşulları kabul etmek '
              'anlamına gelir.',
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(body, style: AppTextStyles.bodyLarge),
      ],
    );
  }
}
