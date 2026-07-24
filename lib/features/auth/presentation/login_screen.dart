import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../shared/providers/hive_boxes.dart';

/// Giriş ekranı — şimdilik VİTRİN. Gerçek hesap sistemi (Faz 2) gelene kadar
/// "Giriş Yap"/"Kayıt Ol"/"Google" butonları kibar bir "yakında" mesajı verir;
/// yalnızca "Misafir Olarak Devam Et" gerçekten uygulamaya götürür.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hesap girişi yakında aktif olacak. Şimdilik misafir olarak devam edebilirsin.')),
    );
  }

  void _continueAsGuest(BuildContext context) {
    Hive.box(HiveBoxes.settings).put('guestContinued', true);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Vitalis', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
                const SizedBox(height: AppSpacing.xl),
                AppCard(
                  elevated: true,
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Tekrar hoş geldiniz',
                          style: Theme.of(context).textTheme.displaySmall, textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Yolculuğunuza devam etmek için giriş yapın.',
                          style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.xl),
                      const _LabeledField(
                        label: 'E-posta',
                        hint: 'name@example.com',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _LabeledField(
                        label: 'Şifre',
                        hint: '••••••••',
                        icon: Icons.lock_outline_rounded,
                        obscure: true,
                        trailing: GestureDetector(
                          onTap: () => _soon(context),
                          child: Text('Unuttunuz mu?',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.primary)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppButton(label: 'Giriş Yap', fullWidth: true, size: AppButtonSize.large, onPressed: () => _soon(context)),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(child: Divider(color: context.colors.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            child: Text('veya', style: Theme.of(context).textTheme.bodySmall),
                          ),
                          Expanded(child: Divider(color: context.colors.border)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'Google ile Giriş Yap',
                        icon: Icons.g_mobiledata_rounded,
                        variant: AppButtonVariant.secondary,
                        fullWidth: true,
                        size: AppButtonSize.large,
                        onPressed: () => _soon(context),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: TextButton(
                          onPressed: () => _continueAsGuest(context),
                          child: Text('Misafir Olarak Devam Et',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.primary)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Hesabınız yok mu?', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: AppSpacing.xs),
                    GestureDetector(
                      onTap: () => _soon(context),
                      child: Text('Kayıt Ol',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.primary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType keyboardType;
  final Widget? trailing;

  const _LabeledField({
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const Spacer(),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          obscureText: obscure,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: context.colors.surfaceAlt,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            border: OutlineInputBorder(borderRadius: AppRadius.mdR, borderSide: BorderSide(color: context.colors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: AppRadius.mdR, borderSide: BorderSide(color: context.colors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: AppRadius.mdR, borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
          ),
        ),
      ],
    );
  }
}
