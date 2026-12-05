import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:seedscan2/pages/detectionPages/corntype_history.dart';
import 'package:seedscan2/pages/detectionPages/historyPage.dart';
import 'package:seedscan2/theme/app_theme.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final extra = (textScale - 1).clamp(0.0, 2.0).toDouble();
    final largeText = textScale > 1.2;
    // Grow the header and the tab strip together so the labels never get
    // squeezed into a fixed-height slot when the system text size is raised.
    final toolbarHeight = 52 + extra * 16;
    final tabHeight = 46 + extra * 18;
    final headerHeight = toolbarHeight + tabHeight + 2 + 10;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(headerHeight),
          child: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor:
                    (isDark ? AppColors.darkSurface : Colors.white).withValues(alpha: 0.72),
                toolbarHeight: toolbarHeight,
                titleSpacing: 16,
                title: Text(
                  'Detection History',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
                  ),
                ),
                bottom: TabBar(
                  // With larger text the two labels no longer fit in equal
                  // halves, so let the tabs scroll instead of fading/clipping.
                  isScrollable: largeText,
                  tabAlignment: largeText ? TabAlignment.center : null,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppColors.leafGreen.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  labelColor: AppColors.leafGreen,
                  unselectedLabelColor:
                      isDark ? AppColors.textOnDarkMuted : AppColors.textSecondary,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  tabs: [
                    Tab(height: tabHeight, text: 'Corn Viability'),
                    Tab(height: tabHeight, text: 'Corn Type'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            HistoryPage(),
            HistoryPage2(),
          ],
        ),
      ),
    );
  }
}
