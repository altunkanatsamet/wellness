import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/organic_pattern.dart';

/// Premium abonelik ekranı — VİTRİN. Gerçek ödeme yok; "Şimdi Abone Ol"
/// kibar bir "yakında" mesajı verir. Faz 4'teki isPremiumProvider/PremiumGate
/// mantığının görsel karşılığı.
class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  static const _freeFeatures = [
    ('Temel aktivite takibi', true),
    ('Standart sağlık metrikleri', true),
    ('Topluluk forumu erişimi', true),
    ('Gelişmiş uyku analizi', false),
    ('Kişiselleştirilmiş beslenme planları', false),
  ];

  static const _premiumFeatures = [
    'Temel plandaki her şey',
    'Gelişmiş uyku ve iyileşme analizi',
    'Kişiselleştirilmiş AI beslenme koçluğu',
    'Sınırsız rehberli meditasyonlar',
    'Öncelikli uzman desteği',
  ];

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Premium abonelik yakında kullanıma sunulacak.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.huge),
        children: [
          Text.rich(
            const TextSpan(children: [
              TextSpan(text: 'Tam Potansiyelinizi\n'),
              TextSpan(text: 'Keşfedin', style: TextStyle(color: AppColors.primary)),
            ]),
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Premium içgörü ve koçlukla yolculuğunuzu yükseltin.',
              style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xl),

          // Ücretsiz plan
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Temel', style: Theme.of(context).textTheme.titleLarge),
                Text('Başlamak için temel araçlar.', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('Ücretsiz', style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(width: AppSpacing.sm),
                    Text('/sonsuza kadar', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final (label, enabled) in _freeFeatures)
                  _FeatureRow(label: label, enabled: enabled, color: context.colors.textSecondary),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: 'Mevcut Plan', variant: AppButtonVariant.secondary, fullWidth: true, onPressed: () {}),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Premium plan (koyu vurgu kart)
          AppCard(
            color: AppColors.secondary,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                OrganicPattern(color: Colors.white, borderRadius: AppRadius.lgR),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 22),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Premium', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.pillR),
                          child: Text('En Popüler',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white)),
                        ),
                      ],
                    ),
                    Text('En üstün sağlık deneyimi.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('₺49,99', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white)),
                        const SizedBox(width: AppSpacing.sm),
                        Text('/aylık', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (final label in _premiumFeatures)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white)),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Şimdi Abone Ol',
                      icon: Icons.bolt_rounded,
                      fullWidth: true,
                      size: AppButtonSize.large,
                      onPressed: () => _soon(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('"Premium\'a geçmek sağlık yolculuğum için en iyi kararımdı. AI koçluğu cebimde kişisel bir antrenör varmış gibi hissettiriyor."',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String label;
  final bool enabled;
  final Color color;
  const _FeatureRow({required this.label, required this.enabled, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(enabled ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 20, color: enabled ? AppColors.success : context.colors.textTertiary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: enabled ? null : context.colors.textTertiary,
                    )),
          ),
        ],
      ),
    );
  }
}
