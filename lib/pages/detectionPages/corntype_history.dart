import 'package:material_ui/material_ui.dart';
import 'package:seedscan2/data/corntype_database_helper.dart';
import 'package:seedscan2/pages/detectionPages/corn_type_stream.dart';
import 'package:seedscan2/pages/detectionPages/ct_graph_details.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class HistoryPage2 extends StatefulWidget {
  const HistoryPage2({super.key});

  @override
  State<HistoryPage2> createState() => _HistoryPage2State();
}

class _HistoryPage2State extends State<HistoryPage2> {
  late Future<List<ModelReading2>> readings2;

  @override
  void initState() {
    super.initState();
    readings2 = DatabaseHelper2().fetchReadings2();
  }

  Future<void> deleteReading2(int id) async {
    await DatabaseHelper2().deleteReading2(id);
    setState(() {
      readings2 = DatabaseHelper2().fetchReadings2();
    });
  }

  Future<void> deleteAllReadings() async {
    await DatabaseHelper2().deleteAllReadings2();
    setState(() {
      readings2 = DatabaseHelper2().fetchReadings2();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: FutureBuilder<List<ModelReading2>>(
          future: readings2,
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
                          child: Text('Saved corn type scans', style: Theme.of(context).textTheme.titleMedium),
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
                      message: 'Saved corn type detections will appear here.',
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
                        final reading2 = data[index];
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReadingDetailsPage2(reading2: reading2),
                                ),
                              );
                            },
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
                                          color: const Color(0xFF4C9BFF).withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Icons.category_outlined, color: Color(0xFF4C9BFF)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Scan result', style: Theme.of(context).textTheme.titleMedium),
                                            const SizedBox(height: 2),
                                            Text(
                                              reading2.timestamp.toString(),
                                              style: Theme.of(context).textTheme.bodyMedium,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                                        onPressed: () => _confirmDeleteOne(reading2.id),
                                        tooltip: 'Delete reading',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: reading2.labelCounts.entries
                                        .map((e) => InfoPill(label: '${e.key}: ${e.value}', color: const Color(0xFF4C9BFF)))
                                        .toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text('Tap to view details',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium),
                                      ),
                                      const Icon(Icons.arrow_forward_ios_rounded,
                                          size: 14, color: Color(0xFF4C9BFF)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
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
        content: const Text('This will permanently remove all saved corn type readings.'),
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
      await deleteReading2(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reading deleted.')));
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
