import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seedscan2/data/corntype_database_helper.dart';
import 'package:seedscan2/data/database_helper.dart';
import 'package:seedscan2/pages/Instructions.dart';
import 'package:seedscan2/pages/aboutApp.dart';
import 'package:seedscan2/pages/authenticate.dart';
import 'package:seedscan2/pages/faq.dart';
import 'package:seedscan2/pages/tips.dart';
import 'package:seedscan2/settings/app_settings.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class AppDescriptions extends StatelessWidget {
  const AppDescriptions({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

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
                    child: const Icon(
                      Icons.settings_suggest_rounded,
                      color: AppColors.leafGreen,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Settings & preferences',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Customize how SeedScan looks, scans, and protects your data.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // -----------------------------------------------------------------
            // Appearance
            // -----------------------------------------------------------------
            const _SectionHeader(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              subtitle: 'Choose how the app looks on your device.',
            ),
            const SizedBox(height: 10),
            GlassPanel(
              padding: const EdgeInsets.all(16),
              borderRadius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme mode', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Follow your system setting, or force light/dark mode.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _ThemeModeSelector(
                    value: settings.themeMode,
                    onChanged: (mode) =>
                        context.read<AppSettings>().setThemeMode(mode),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // -----------------------------------------------------------------
            // Behavior
            // -----------------------------------------------------------------
            const _SectionHeader(
              icon: Icons.tune_rounded,
              title: 'Behavior',
              subtitle: 'Control motion, feedback, and where the app starts.',
            ),
            const SizedBox(height: 10),
            GlassPanel(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              borderRadius: 22,
              child: Column(
                children: [
                  _SwitchRow(
                    icon: Icons.vibration_rounded,
                    title: 'Haptic feedback',
                    subtitle: 'Light vibration when switching tabs.',
                    value: settings.hapticsEnabled,
                    onChanged: (value) =>
                        context.read<AppSettings>().setHapticsEnabled(value),
                  ),
                  const _RowDivider(),
                  _SwitchRow(
                    icon: Icons.animation_rounded,
                    title: 'Reduce motion',
                    subtitle:
                        'Use simpler transitions for navigation and the bottom bar.',
                    value: settings.reduceMotion,
                    onChanged: (value) =>
                        context.read<AppSettings>().setReduceMotion(value),
                  ),
                  const _RowDivider(),
                  _StartTabRow(
                    value: settings.startTab,
                    onChanged: (index) =>
                        context.read<AppSettings>().setStartTab(index),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // -----------------------------------------------------------------
            // Scan defaults
            // -----------------------------------------------------------------
            const _SectionHeader(
              icon: Icons.center_focus_strong_rounded,
              title: 'Scan defaults',
              subtitle: 'Applied to both viability and corn-type live scans.',
            ),
            const SizedBox(height: 10),
            GlassPanel(
              padding: const EdgeInsets.all(16),
              borderRadius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SliderRow(
                    icon: Icons.verified_outlined,
                    title: 'Detection confidence',
                    subtitle:
                        'Higher values show fewer, more certain detections.',
                    valueLabel:
                        '${(settings.confidenceThreshold * 100).round()}%',
                    value: settings.confidenceThreshold,
                    min: AppSettings.minConfidence,
                    max: AppSettings.maxConfidence,
                    divisions:
                        ((AppSettings.maxConfidence - AppSettings.minConfidence) *
                                20)
                            .round(),
                    onChanged: (value) => context
                        .read<AppSettings>()
                        .setConfidenceThreshold(value),
                  ),
                  const SizedBox(height: 10),
                  const _RowDivider(),
                  const SizedBox(height: 10),
                  _SliderRow(
                    icon: Icons.timer_outlined,
                    title: 'Auto-stop scan duration',
                    subtitle:
                        'How long a live scan runs before stopping automatically.',
                    valueLabel: '${settings.scanDurationSeconds} sec',
                    value: settings.scanDurationSeconds.toDouble(),
                    min: AppSettings.minScanDurationSeconds.toDouble(),
                    max: AppSettings.maxScanDurationSeconds.toDouble(),
                    divisions: AppSettings.maxScanDurationSeconds -
                        AppSettings.minScanDurationSeconds,
                    onChanged: (value) => context
                        .read<AppSettings>()
                        .setScanDurationSeconds(value.round()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // -----------------------------------------------------------------
            // Security & privacy
            // -----------------------------------------------------------------
            const _SectionHeader(
              icon: Icons.shield_outlined,
              title: 'Security & privacy',
              subtitle: 'Protect access and understand how your data is handled.',
            ),
            const SizedBox(height: 10),
            GlassPanel(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              borderRadius: 22,
              child: Column(
                children: [
                  _SwitchRow(
                    icon: Icons.fingerprint_rounded,
                    title: 'App lock on launch',
                    subtitle:
                        'Require biometric verification when SeedScan opens.',
                    value: settings.appLockEnabled,
                    onChanged: (value) =>
                        context.read<AppSettings>().setAppLockEnabled(value),
                  ),
                  const _RowDivider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                AppColors.leafGreen.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.phone_android_rounded,
                            size: 18,
                            color: AppColors.leafGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Scan results and history are stored on this device. Detection runs on-device using the bundled models.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AuthenticateBiometric(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.lock_outline_rounded),
                        label: const Text('Lock now'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.deepForest,
                          side: BorderSide(
                            color:
                                AppColors.leafGreen.withValues(alpha: 0.35),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // -----------------------------------------------------------------
            // Data & storage
            // -----------------------------------------------------------------
            const _SectionHeader(
              icon: Icons.storage_rounded,
              title: 'Data & storage',
              subtitle: 'Manage scan history saved on this device.',
            ),
            const SizedBox(height: 10),
            GlassPanel(
              padding: const EdgeInsets.all(14),
              borderRadius: 22,
              child: Column(
                children: [
                  _ActionRow(
                    icon: Icons.delete_outline_rounded,
                    iconColor: const Color(0xFFCB6A2A),
                    title: 'Clear viability history',
                    subtitle: 'Remove saved corn viability scan records.',
                    buttonLabel: 'Clear',
                    onPressed: () => _confirmAndClear(
                      context,
                      title: 'Clear viability history?',
                      message:
                          'This will permanently delete all saved corn viability scan records from this device.',
                      action: () => DatabaseHelper().deleteAllReadings(),
                      successMessage: 'Viability history cleared.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const _RowDivider(),
                  const SizedBox(height: 8),
                  _ActionRow(
                    icon: Icons.delete_outline_rounded,
                    iconColor: const Color(0xFFCB6A2A),
                    title: 'Clear corn type history',
                    subtitle: 'Remove saved corn type scan records.',
                    buttonLabel: 'Clear',
                    onPressed: () => _confirmAndClear(
                      context,
                      title: 'Clear corn type history?',
                      message:
                          'This will permanently delete all saved corn type scan records from this device.',
                      action: () => DatabaseHelper2().deleteAllReadings2(),
                      successMessage: 'Corn type history cleared.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const _RowDivider(),
                  const SizedBox(height: 8),
                  _ActionRow(
                    icon: Icons.delete_sweep_rounded,
                    iconColor: AppColors.danger,
                    title: 'Clear all scan history',
                    subtitle: 'Remove both viability and corn type records.',
                    buttonLabel: 'Clear all',
                    destructive: true,
                    onPressed: () => _confirmAndClear(
                      context,
                      title: 'Clear all scan history?',
                      message:
                          'This will permanently delete ALL saved scan records (viability and corn type) from this device.',
                      action: () async {
                        await DatabaseHelper().deleteAllReadings();
                        await DatabaseHelper2().deleteAllReadings2();
                      },
                      successMessage: 'All scan history cleared.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // -----------------------------------------------------------------
            // Help & about
            // -----------------------------------------------------------------
            const _SectionHeader(
              icon: Icons.help_outline_rounded,
              title: 'Help & about',
              subtitle: 'Learn more about SeedScan and get support.',
            ),
            const SizedBox(height: 10),
            _buildHelpCards(context),
            const SizedBox(height: 12),
            GlassPanel(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              borderRadius: 22,
              child: Column(
                children: [
                  _NavRow(
                    icon: Icons.info_outline_rounded,
                    title: 'App version',
                    subtitle: 'SeedScan $kAppVersion (build $kAppBuildNumber)',
                    onTap: () => _showAbout(context),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.article_outlined,
                    title: 'Open source licenses',
                    subtitle: 'View licenses for packages used by SeedScan.',
                    onTap: () {
                      showLicensePage(
                        context: context,
                        applicationName: 'SeedScan',
                        applicationVersion: '$kAppVersion+$kAppBuildNumber',
                        applicationIcon: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Image.asset(
                            'assets/images/logo1.png',
                            width: 56,
                            height: 56,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // -----------------------------------------------------------------
            // Reset
            // -----------------------------------------------------------------
            const _SectionHeader(
              icon: Icons.restart_alt_rounded,
              title: 'Reset',
              subtitle: 'Restore app preferences to their original values.',
            ),
            const SizedBox(height: 10),
            GlassPanel(
              padding: const EdgeInsets.all(16),
              borderRadius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This resets appearance, behavior, scan defaults, and app-lock preferences. Your scan history is not deleted.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmReset(context),
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Reset settings to defaults'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: BorderSide(
                          color: AppColors.leafGreen.withValues(alpha: 0.35),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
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

  Widget _buildHelpCards(BuildContext context) {
    final items = [
      _HelpItem(
        title: 'About App',
        subtitle: 'What SeedScan does',
        imagePath: 'assets/icons/mobileApp.png',
        color: const Color(0xFF4CAF50),
        page: const AboutApp(),
      ),
      _HelpItem(
        title: 'User Manual',
        subtitle: 'How to use the app',
        imagePath: 'assets/images/manual.png',
        color: const Color(0xFF2E7D6B),
        page: HelpFeedback(),
      ),
      _HelpItem(
        title: 'Tips',
        subtitle: 'Get better scan results',
        imagePath: 'assets/images/tipLogo.png',
        color: const Color(0xFFF2A93B),
        page: TipsPage(),
      ),
      _HelpItem(
        title: 'FAQ',
        subtitle: 'Common questions',
        imagePath: 'assets/images/faq.png',
        color: const Color(0xFF5B8DEF),
        page: FAQPage(),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final columns = (constraints.maxWidth < 300 || textScale > 1.35) ? 1 : 2;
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
                child: _HelpCard(item: item),
              ),
          ],
        );
      },
    );
  }

  Future<void> _confirmAndClear(
    BuildContext context, {
    required String title,
    required String message,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not clear history. Please try again.'),
        ),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset settings?'),
        content: const Text(
          'Appearance, behavior, scan defaults, and app-lock preferences will be restored to their defaults. Your scan history will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AppSettings>().resetToDefaults();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings reset to defaults.')),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'SeedScan',
      applicationVersion: '$kAppVersion (build $kAppBuildNumber)',
      applicationIcon: Image.asset(
        'assets/images/logo1.png',
        width: 56,
        height: 56,
      ),
      children: const [
        Text(
          'SeedScan uses on-device machine learning to help analyze corn seed viability and corn type. Scan results and history are stored locally on your device.',
        ),
      ],
    );
  }
}

/* -------------------------------------------------------------------------- */
/* Shared section / row widgets                                               */
/* -------------------------------------------------------------------------- */

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.leafGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 12,
      endIndent: 12,
      color: AppColors.leafGreen.withValues(alpha: 0.12),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.leafGreen.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.leafGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: title,
            child: Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeTrackColor: AppColors.leafGreen,
              activeThumbColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector({required this.value, required this.onChanged});

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    const options = <(ThemeMode, String, IconData)>[
      (ThemeMode.system, 'System', Icons.brightness_auto_rounded),
      (ThemeMode.light, 'Light', Icons.light_mode_rounded),
      (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            avatar: Icon(
              option.$3,
              size: 18,
              color: value == option.$1 ? AppColors.deepForest : null,
            ),
            label: Text(option.$2),
            selected: value == option.$1,
            onSelected: (_) => onChanged(option.$1),
            selectedColor: AppColors.leafGreen.withValues(alpha: 0.18),
            labelStyle: TextStyle(
              color: value == option.$1 ? AppColors.deepForest : null,
              fontWeight:
                  value == option.$1 ? FontWeight.w700 : FontWeight.w500,
            ),
            side: BorderSide(
              color: value == option.$1
                  ? AppColors.leafGreen.withValues(alpha: 0.45)
                  : AppColors.leafGreen.withValues(alpha: 0.18),
            ),
          ),
      ],
    );
  }
}

class _StartTabRow extends StatelessWidget {
  const _StartTabRow({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  static const _labels = <String>[
    'Home',
    'History',
    'Scan',
    'Calc',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safeValue = value.clamp(0, _labels.length - 1).toInt();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.leafGreen.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.home_outlined,
              size: 18,
              color: AppColors.leafGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Default start tab', style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  'Choose which tab opens when you launch SeedScan.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _labels.length; i++)
                      ChoiceChip(
                        label: Text(_labels[i]),
                        selected: i == safeValue,
                        onSelected: (_) => onChanged(i),
                        selectedColor:
                            AppColors.leafGreen.withValues(alpha: 0.18),
                        labelStyle: TextStyle(
                          color: i == safeValue
                              ? AppColors.deepForest
                              : null,
                          fontWeight:
                              i == safeValue ? FontWeight.w700 : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: i == safeValue
                              ? AppColors.leafGreen.withValues(alpha: 0.45)
                              : AppColors.leafGreen.withValues(alpha: 0.18),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.leafGreen.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.leafGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.leafGreen.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                valueLabel,
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          activeColor: AppColors.leafGreen,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.destructive = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(subtitle, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor:
                destructive ? AppColors.danger : AppColors.deepForest,
          ),
          child: Text(buttonLabel),
        ),
      ],
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.leafGreen.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.leafGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.leafGreen),
          ],
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({required this.item});
  final _HelpItem item;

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

class _HelpItem {
  const _HelpItem({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.color,
    required this.page,
  });

  final String title;
  final String subtitle;
  final String imagePath;
  final Color color;
  final Widget page;
}
