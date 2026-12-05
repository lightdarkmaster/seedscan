import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seedscan2/pages/app_descriptions.dart';
import 'package:seedscan2/pages/calculatorPage.dart';
import 'package:seedscan2/pages/detectionPages/history_tab.dart';
import 'package:seedscan2/pages/detectionPages/liveStreamOptions.dart';
import 'package:seedscan2/pages/homescreen.dart';
import 'package:seedscan2/settings/app_settings.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_bottom_nav.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _page = 0;

  @override
  void initState() {
    super.initState();
    // Open the tab the user picked in Settings > Behaviour.
    final settings = context.read<AppSettings>();
    _page = settings.startTab.clamp(0, 4).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<AppSettings>();
    // Keep the two-line app bar title readable when the user increases the
    // system font size instead of letting the Column overflow the toolbar.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final toolbarHeight =
        72 + (textScale - 1).clamp(0.0, 2.0).toDouble() * 26;
    final pageTransitionDuration = settings.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      // Let page content scroll behind the frosted-glass navigation bar so the
      // blur has something to refract.
      extendBody: true,
      appBar: _page != 1
          ? PreferredSize(
              preferredSize: Size.fromHeight(toolbarHeight),
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: AppBar(
                    toolbarHeight: toolbarHeight,
                    backgroundColor: (isDark ? AppColors.darkSurface : Colors.white)
                        .withValues(alpha: 0.72),
                    surfaceTintColor: Colors.transparent,
                    leadingWidth: 62,
                    leading: Padding(
                      padding: const EdgeInsets.only(left: 14),
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.leafGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Image.asset('assets/images/logo1.png'),
                      ),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getAppBarTitle(_page),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          _getAppBarSubtitle(_page),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.textOnDarkMuted : AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      IconButton(
                        tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
                        onPressed: () =>
                            context.read<AppSettings>().toggleTheme(
                                  Theme.of(context).brightness,
                                ),
                        icon: Icon(
                          isDark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: AppBottomNav(
        currentIndex: _page,
        onTap: (index) {
          if (index == _page) return;
          setState(() => _page = index);
        },
        items: const [
          AppBottomNavItem(icon: Icons.home_rounded, label: 'Home'),
          AppBottomNavItem(icon: Icons.history_rounded, label: 'History'),
          AppBottomNavItem(icon: Icons.center_focus_strong_rounded, label: 'Scan'),
          AppBottomNavItem(icon: Icons.calculate_rounded, label: 'Calc'),
          AppBottomNavItem(icon: Icons.settings_rounded, label: 'Settings'),
        ],
      ),
      body: AnimatedSwitcher(
        duration: pageTransitionDuration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );
          final slide = Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: fade,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_page),
          child: getPage(_page),
        ),
      ),
    );
  }

  Widget getPage(int page) {
    switch (page) {
      case 0:
        return const HomeWidget();
      case 1:
        return HistoryTab();
      case 2:
        return const LiveStreamOptions();
      case 3:
        return const CalculatorPage();
      case 4:
        return const AppDescriptions();
      default:
        return const HomeWidget();
    }
  }

  String _getAppBarTitle(int page) {
    switch (page) {
      case 0:
        return 'Home';
      case 1:
        return 'History';
      case 2:
        return 'Seed Scanner';
      case 3:
        return 'Harvest Calculator';
      case 4:
        return 'Settings';
      default:
        return 'SeedScan';
    }
  }

  String _getAppBarSubtitle(int page) {
    switch (page) {
      case 0:
        return 'Learn and explore corn varieties';
      case 1:
        return 'Review your past detection results';
      case 2:
        return 'Scan seeds with live AI detection';
      case 3:
        return 'Estimate yield from viable seeds';
      case 4:
        return 'App info, help, and preferences';
      default:
        return '';
    }
  }
}
