import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/providers/user_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final isDark    = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          // Hesap bilgisi
          userAsync.when(
            data: (user) => user == null
                ? const SizedBox.shrink()
                : _SectionHeader(title: user.displayName ?? user.username),
            loading: () => const SizedBox.shrink(),
            error:   (_, __) => const SizedBox.shrink(),
          ),

          _SettingsTile(
            icon: Icons.person_outline,
            title: 'Kullanıcı adı',
            subtitle: userAsync.valueOrNull?.username != null
                ? '@${userAsync.valueOrNull!.username}'
                : '',
          ),

          const Divider(indent: AppSpacing.xl),
          const _SectionHeader(title: 'Görünüm'),

          _SettingsTile(
            icon: Icons.brightness_6_outlined,
            title: 'Tema',
            subtitle: isDark ? 'Koyu' : 'Açık',
            trailing: Switch(
              value: isDark,
              onChanged: (_) {
                // Theme switching handled via ThemeMode — placeholder for future
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tema ayarı yakında')),
                );
              },
            ),
          ),

          const Divider(indent: AppSpacing.xl),
          const _SectionHeader(title: 'Uygulama'),

          _SettingsTile(
            icon: Icons.info_outline,
            title: 'Versiyon',
            subtitle: '1.0.0',
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Gizlilik Politikası',
            onTap: () => context.push('/privacy'),
          ),
          _SettingsTile(
            icon: Icons.article_outlined,
            title: 'Kullanım Koşulları',
            onTap: () => context.push('/terms'),
          ),

          const Divider(indent: AppSpacing.xl),

          // Çıkış
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Çıkış Yap'),
                    content: const Text('Hesabından çıkmak istediğine emin misin?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('İptal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Çıkış Yap',
                            style: TextStyle(color: AppColors.danger)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(authProvider.notifier).signOut();
                  if (context.mounted) context.go('/landing');
                }
              },
              icon: const Icon(Icons.logout, color: AppColors.danger),
              label: const Text('Çıkış Yap',
                  style: TextStyle(color: AppColors.danger)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.danger),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.sm),
      child: Text(
        title,
        style: AppTextStyles.labelLarge.copyWith(color: AppColors.textSecondaryLight),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary600),
      title: Text(title, style: AppTextStyles.bodyLarge),
      subtitle: subtitle != null && subtitle!.isNotEmpty
          ? Text(subtitle!, style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondaryLight))
          : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
    );
  }
}
