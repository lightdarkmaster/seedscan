import 'package:flutter/material.dart';
import 'package:seedscan2/pages/Instructions.dart';
import 'package:seedscan2/pages/aboutApp.dart';
import 'package:seedscan2/pages/authenticate.dart';
import 'package:seedscan2/pages/faq.dart';
import 'package:seedscan2/pages/tips.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class AppDescriptions extends StatelessWidget {
  const AppDescriptions({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      _SettingsItem(
        title: 'About App',
        subtitle: 'What SeedScan does',
        icon: Icons.info_outline_rounded,
        imagePath: 'assets/icons/mobileApp.png',
        color: const Color(0xFF4CAF50),
        page: const AboutApp(),
      ),
      _SettingsItem(
        title: 'User Manual',
        subtitle: 'How to use the app',
        icon: Icons.menu_book_rounded,
        imagePath: 'assets/images/manual.png',
        color: const Color(0xFF2E7D6B),
        page: HelpFeedback(),
      ),
      _SettingsItem(
        title: 'Tips',
        subtitle: 'Get better scan results',
        icon: Icons.tips_and_updates_outlined,
        imagePath: 'assets/images/tipLogo.png',
        color: const Color(0xFFF2A93B),
        page: TipsPage(),
      ),
      _SettingsItem(
        title: 'FAQ',
        subtitle: 'Common questions',
        icon: Icons.help_outline_rounded,
        imagePath: 'assets/images/faq.png',
        color: const Color(0xFF5B8DEF),
        page: FAQPage(),
      ),
    ];

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24 + bottomNavClearance(context),
          ),
          children: [
            GlassPanel(
              padding: const EdgeInsets.all(20),
              borderRadius: 26,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.leafGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.settings_suggest_rounded,
                        color: AppColors.leafGreen, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Settings & support', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Learn more about SeedScan, review tips, and manage your session.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // A Wrap keeps every card at its natural height, so the cards can
            // never overflow a fixed grid tile. It also collapses to a single
            // column on narrow screens or with large accessibility text.
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale =
                    MediaQuery.textScalerOf(context).scale(1);
                final columns =
                    (constraints.maxWidth < 300 || textScale > 1.35) ? 1 : 2;
                const spacing = 14.0;
                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final item in items)
                      SizedBox(
                        width: cardWidth,
                        child: _SettingsCard(item: item),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            GlassPanel(
              padding: const EdgeInsets.all(16),
              borderRadius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Session', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Lock the app and return to biometric sign-in.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AuthenticateBiometric(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.lock_outline_rounded),
                      label: const Text('Logout'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: BorderSide(color: AppColors.leafGreen.withValues(alpha: 0.35)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.item});
  final _SettingsItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => item.page),
          );
        },
        child: GlassPanel(
          padding: const EdgeInsets.all(16),
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Image.asset(item.imagePath, fit: BoxFit.contain),
              ),
              const SizedBox(height: 14),
              Text(item.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(item.subtitle, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 10),
              Icon(Icons.arrow_forward_rounded, color: item.color, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsItem {
  const _SettingsItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.imagePath,
    required this.color,
    required this.page,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String imagePath;
  final Color color;
  final Widget page;
}
