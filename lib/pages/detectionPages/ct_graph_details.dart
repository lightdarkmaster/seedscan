import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seedscan2/pages/detectionPages/corn_type_stream.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class ReadingDetailsPage2 extends StatelessWidget {
  final ModelReading2 reading2;

  const ReadingDetailsPage2({super.key, required this.reading2});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = reading2.labelCounts.entries.toList();
    final total =
        reading2.labelCounts.values.fold<int>(0, (sum, count) => sum + count);

    List<BarChartGroupData> createBarData() {
      return List.generate(entries.length, (index) {
        final entry = entries[index];
        return BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: entry.value.toDouble(),
              color: _colorForLabel(entry.key),
              width: 18,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ],
        );
      });
    }

    List<PieChartSectionData> createPieData() {
      if (total == 0) return [];
      return entries.map((entry) {
        final percentage = (entry.value / total) * 100;
        return PieChartSectionData(
          color: _colorForLabel(entry.key),
          value: percentage,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 62,
          titleStyle: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        );
      }).toList();
    }

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(
                children: [
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded)),
                  const SizedBox(width: 4),
                  Expanded(
                      child: Text('Scan details',
                          style: theme.textTheme.titleLarge)),
                ],
              ),
              const SizedBox(height: 8),
              GlassPanel(
                padding: const EdgeInsets.all(18),
                borderRadius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle(
                      title: 'Detection results',
                      subtitle: 'Summary of the saved corn type scan.',
                    ),
                    const SizedBox(height: 14),
                    Text(reading2.timestamp.toString(),
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: entries
                          .map((e) => InfoPill(
                              label: '${e.key}: ${e.value}',
                              color: _colorForLabel(e.key)))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassPanel(
                padding: const EdgeInsets.all(18),
                borderRadius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Results graph', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 280,
                      child: entries.isEmpty
                          ? const Center(child: Text('No data to chart.'))
                          : BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                borderData: FlBorderData(show: false),
                                gridData: const FlGridData(
                                    show: true, drawVerticalLine: false),
                                barGroups: createBarData(),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(
                                      sideTitles:
                                          SideTitles(showTitles: false)),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 36,
                                      getTitlesWidget: (value, meta) => Text(
                                          value.toInt().toString(),
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(fontSize: 11)),
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final index = value.toInt();
                                        if (index < 0 ||
                                            index >= entries.length)
                                          return const SizedBox.shrink();
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8),
                                          child: Text(entries[index].key,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(fontSize: 11),
                                              textAlign: TextAlign.center),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassPanel(
                padding: const EdgeInsets.all(18),
                borderRadius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Results distribution',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 260,
                      child: total == 0
                          ? const Center(child: Text('No data to chart.'))
                          : PieChart(
                              PieChartData(
                                  sections: createPieData(),
                                  centerSpaceRadius: 42,
                                  sectionsSpace: 2),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _colorForLabel(String label) {
    final key = label.toLowerCase();
    if (key.contains('white')) return const Color(0xFF90A4AE);
    if (key.contains('sweet')) return const Color(0xFFF2A93B);
    return AppColors.leafGreen;
  }
}
