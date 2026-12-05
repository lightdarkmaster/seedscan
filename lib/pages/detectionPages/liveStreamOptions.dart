import 'package:material_ui/material_ui.dart';
import 'package:seedscan2/pages/detectionPages/corn_type_stream.dart';
import 'package:seedscan2/pages/detectionPages/liveViabilityDetectionPage.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class LiveStreamOptions extends StatefulWidget {
  const LiveStreamOptions({super.key});

  @override
  State<LiveStreamOptions> createState() => _LiveStreamOptionsState();
}

class _LiveStreamOptionsState extends State<LiveStreamOptions> {
  @override
  Widget build(BuildContext context) {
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
            const SectionTitle(
              title: 'Choose a scan mode',
              subtitle: 'Use your camera to detect corn viability or identify corn type in real time.',
            ),
            const SizedBox(height: 16),
            _buildModeCard(
              context,
              title: 'Corn Viability Detection',
              description: 'Analyze seeds live and estimate which ones are viable, less viable, or non-viable.',
              imagePath: 'assets/gifs/CornType.gif',
              icon: Icons.spa_rounded,
              accent: AppColors.leafGreen,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const YoloVideo()),
                );
              },
              onInfoPressed: () {
                _showInfoDialog(
                  context,
                  'Corn Viability Detection',
                  'This mode uses the on-device viability model to detect seeds from the live camera feed, count detected labels, and estimate harvest from viable seeds. You can save a reading to history for later review.',
                );
              },
            ),
            const SizedBox(height: 16),
            _buildModeCard(
              context,
              title: 'Corn Type Detection',
              description: 'Identify corn types from the live camera feed using the on-device type classification model.',
              imagePath: 'assets/gifs/LiveDemo.gif',
              icon: Icons.category_rounded,
              accent: const Color(0xFF4C9BFF),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const YoloVideo3()),
                );
              },
              onInfoPressed: () {
                _showInfoDialog(
                  context,
                  'Corn Type Detection',
                  'This mode uses the on-device corn type model to detect and label corn types in real time. You can save a reading to history and review the distribution later.',
                );
              },
            ),
            const SizedBox(height: 12),
            GlassPanel(
              padding: const EdgeInsets.all(14),
              borderRadius: 18,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.tips_and_updates_outlined, color: AppColors.leafGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'For best results, use good lighting, keep seeds in frame, and hold the camera steady during detection.',
                      style: Theme.of(context).textTheme.bodyMedium,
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

  Widget _buildModeCard(
    BuildContext context, {
    required String title,
    required String description,
    required String imagePath,
    required IconData icon,
    required Color accent,
    required VoidCallback onPressed,
    required VoidCallback onInfoPressed,
  }) {
    final theme = Theme.of(context);
    return GlassPanel(
      padding: const EdgeInsets.all(14),
      borderRadius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
              IconButton(
                icon: Icon(Icons.info_outline_rounded, color: accent),
                onPressed: onInfoPressed,
                tooltip: 'About this mode',
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(imagePath, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 14),
          Text(description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow_rounded),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text('Start Live Scan', textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
