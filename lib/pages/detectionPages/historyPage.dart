import 'package:material_ui/material_ui.dart';
import 'package:seedscan2/data/database_helper.dart';
import 'package:seedscan2/pages/detectionPages/graph_details.dart';
import 'package:seedscan2/pages/detectionPages/liveViabilityDetectionPage.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<ModelReading>> readings;

  @override
  void initState() {
    super.initState();
    readings = DatabaseHelper().fetchReadings();
  }

  Future<void> deleteReading(int id) async {
    await DatabaseHelper().deleteReading(id);
    setState(() {
      readings = DatabaseHelper().fetchReadings();
    });
  }

  Future<void> deleteAllReadings() async {
    await DatabaseHelper().deleteAllReadings();
    setState(() {
      readings = DatabaseHelper().fetchReadings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: FutureBuilder<List<ModelReading>>(
          future: readings,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _StateMessage(
                icon: Icons.error_outline_rounded,
                title: 'Could not load history',
                message: '${snapshot.error}',
              );
            }
            final data = snapshot.data ?? [];
            // A scroll view (instead of a fixed header plus an Expanded list)
            // keeps the page usable when the tab body is very short, such as
            // in landscape with a large system text size.
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Saved viability scans',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (data.isNotEmpty)
                          TextButton.icon(
                            onPressed: _confirmDeleteAll,
                            icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.danger),
                            label: const Text('Clear all', style: TextStyle(color: AppColors.danger)),
                          ),
                      ],
                    ),
                  ),
                ),
                if (data.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _StateMessage(
                      icon: Icons.history_toggle_off_rounded,
                      title: 'No history yet',
                      message: 'Saved corn viability detections will appear here.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      4,
                      16,
                      24 + bottomNavClearance(context),
                    ),
                    sliver: SliverList.separated(
                      itemCount: data.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final reading = data[index];
                        return _ReadingCard(
                          timestamp: reading.timestamp.toString(),
                          labelCounts: reading.labelCounts,
                          estimatedHarvest: reading.calculateEstimatedHarvest(),
                          accent: AppColors.leafGreen,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReadingDetailsPage(reading: reading),
                              ),
                            );
                          },
                          onDelete: () => _confirmDeleteOne(reading.id),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete all history?'),
        content: const Text('This will permanently remove all saved viability readings.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete all', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await deleteAllReadings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('History deleted successfully.')));
    }
  }

  Future<void> _confirmDeleteOne(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete this reading?'),
        content: const Text('This saved reading will be removed from your history.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await deleteReading(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reading deleted.')));
    }
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({
    required this.timestamp,
    required this.labelCounts,
    required this.accent,
    required this.onTap,
    required this.onDelete,
    this.estimatedHarvest,
  });

  final String timestamp;
  final Map<String, int> labelCounts;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final int? estimatedHarvest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: GlassPanel(
          padding: const EdgeInsets.all(16),
          borderRadius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.analytics_outlined, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Scan result', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(timestamp, style: theme.textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                    onPressed: onDelete,
                    tooltip: 'Delete reading',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: labelCounts.entries
                    .map((e) => InfoPill(label: '${e.key}: ${e.value}', color: _colorForLabel(e.key)))
                    .toList(),
              ),
              if (estimatedHarvest != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Estimated harvest: $estimatedHarvest corn pieces',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.leafGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text('Tap to view details',
                        style: theme.textTheme.bodyMedium),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 14, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _colorForLabel(String label) {
    switch (label.toLowerCase()) {
      case 'viable':
        return AppColors.success;
      case 'less-viable':
      case 'less viable':
        return AppColors.warning;
      case 'non-viable':
      case 'non viable':
        return AppColors.danger;
      default:
        return AppColors.leafGreen;
    }
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + bottomNavClearance(context),
        ),
        child: GlassPanel(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42, color: AppColors.leafGreen),
              const SizedBox(height: 12),
              Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(message, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
