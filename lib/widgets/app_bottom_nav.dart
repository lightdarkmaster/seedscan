import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:seedscan2/settings/app_settings.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class AppBottomNavItem {
  const AppBottomNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// A floating, frosted-glass bottom navigation bar.
///
/// The bar is a rounded, translucent panel that blurs whatever scrolls behind
/// it, giving the page a premium glassmorphism finish. A soft green highlight
/// glides between items while icons and labels cross-fade their colour and
/// scale, so switching tabs feels fluid rather than abrupt.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  static const double baseBarHeight = 72;
  static const double kBottomNavTextScaleStride = 16;

  /// Horizontal padding between the bar edge and the first/last item.
  static const double _edgeInset = 8;

  /// Vertical inset of the sliding highlight inside the bar.
  static const double _pillInset = 8;

  /// Corner radius shared by the bar and its outer clipping layer.
  static const double _barRadius = 28;

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppBottomNavItem> items;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = context.select<AppSettings, bool>(
      (settings) => settings.reduceMotion,
    );
    // Grow the bar with accessibility text scaling so the icon + label column
    // always has room and never overflows vertically.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final extraHeight =
        (textScale - 1).clamp(0.0, 1.5).toDouble() * kBottomNavTextScaleStride;
    final barHeight = baseBarHeight + extraHeight;
    final radius = BorderRadius.circular(_barRadius);
    final highlightDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 380);

    // Light and dark glass tint. Both keep enough transparency for the blur to
    // read as glass while staying legible over the app's gradient background.
    final glassGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [
              Colors.white.withValues(alpha: 0.15),
              Colors.white.withValues(alpha: 0.05),
            ]
          : [
              Colors.white.withValues(alpha: 0.66),
              Colors.white.withValues(alpha: 0.42),
            ],
    );
    final glassBorder = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.88);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Container(
        width: double.infinity,
        height: barHeight,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            // Deep, soft drop shadow lifts the bar off the page.
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.46 : 0.16),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
            // Green ambient glow keeps the bar tied to the brand palette.
            BoxShadow(
              color: AppColors.leafGreen.withValues(
                alpha: isDark ? 0.16 : 0.20,
              ),
              blurRadius: 22,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: glassGradient,
                borderRadius: radius,
                border: Border.all(color: glassBorder, width: 1.2),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Stack(
                  children: [
                    // Diagonal sheen: a soft reflection across the top-left of
                    // the glass so the surface reads as polished, not flat.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(
                                  alpha: isDark ? 0.10 : 0.26,
                                ),
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(
                                  alpha: isDark ? 0.03 : 0.07,
                                ),
                              ],
                              stops: const [0.0, 0.52, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth =
                            (constraints.maxWidth - _edgeInset * 2) /
                                items.length;
                        return Stack(
                          children: [
                            // Sliding active highlight. AnimatedPositioned
                            // interpolates the offset whenever the selection
                            // changes, so the glow glides between tabs.
                            AnimatedPositioned(
                              duration: highlightDuration,
                              curve: Curves.easeOutCubic,
                              left: _edgeInset + currentIndex * itemWidth,
                              top: _pillInset,
                              bottom: _pillInset,
                              width: itemWidth,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? [
                                              AppColors.leafGreen.withValues(
                                                alpha: 0.38,
                                              ),
                                              AppColors.seedGreen.withValues(
                                                alpha: 0.15,
                                              ),
                                            ]
                                          : [
                                              AppColors.leafGreen.withValues(
                                                alpha: 0.20,
                                              ),
                                              AppColors.seedGreen.withValues(
                                                alpha: 0.11,
                                              ),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.26)
                                          : AppColors.leafGreen.withValues(
                                              alpha: 0.30,
                                            ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.leafGreen.withValues(
                                          alpha: isDark ? 0.32 : 0.14,
                                        ),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: _edgeInset,
                              ),
                              child: Row(
                                children: [
                                  for (var i = 0; i < items.length; i++)
                                    Expanded(
                                      child: _AppBottomNavButton(
                                        item: items[i],
                                        selected: i == currentIndex,
                                        reduceMotion: reduceMotion,
                                        onTap: () => onTap(i),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppBottomNavButton extends StatefulWidget {
  const _AppBottomNavButton({
    required this.item,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final AppBottomNavItem item;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  State<_AppBottomNavButton> createState() => _AppBottomNavButtonState();
}

class _AppBottomNavButtonState extends State<_AppBottomNavButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = widget.selected;
    // On light glass the foreground is deep forest for contrast; on dark glass
    // it stays white. Both fade smoothly between selected and idle states.
    final activeForeground = isDark ? Colors.white : AppColors.deepForest;
    final idleForeground = isDark
        ? Colors.white.withValues(alpha: 0.68)
        : AppColors.textPrimary.withValues(alpha: 0.80);
    final foreground = selected ? activeForeground : idleForeground;
    final radius = BorderRadius.circular(20);
    final focusTint = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : AppColors.leafGreen.withValues(alpha: 0.14);
    final shadows = isDark
        ? const [
            Shadow(
              color: Color(0x59000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ]
        : null;
    final shortDuration =
        widget.reduceMotion ? Duration.zero : const Duration(milliseconds: 240);
    final motionDuration =
        widget.reduceMotion ? Duration.zero : const Duration(milliseconds: 300);

    return Semantics(
      button: true,
      selected: selected,
      label: widget.item.label,
      child: InkWell(
        onTap: () {
          // A light selection tick makes the bar feel tactile on mobile, unless
          // the user turned haptics off in Settings.
          if (context.read<AppSettings>().hapticsEnabled) {
            HapticFeedback.selectionClick();
          }
          widget.onTap();
        },
        onFocusChange: (value) {
          if (_focused != value) {
            setState(() => _focused = value);
          }
        },
        borderRadius: radius,
        mouseCursor: SystemMouseCursors.click,
        splashColor: focusTint,
        highlightColor: focusTint.withValues(alpha: 0.6),
        hoverColor: focusTint.withValues(alpha: 0.6),
        focusColor: focusTint,
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: shortDuration,
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                width: 1.5,
                color: _focused
                    ? (isDark
                        ? Colors.white.withValues(alpha: 0.55)
                        : AppColors.leafGreen.withValues(alpha: 0.55))
                    : Colors.transparent,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: _focused ? 1.08 : (selected ? 1.06 : 0.92),
                  duration: motionDuration,
                  curve: Curves.easeOutCubic,
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: foreground),
                    duration: motionDuration,
                    curve: Curves.easeOutCubic,
                    builder: (context, color, _) => Icon(
                      widget.item.icon,
                      size: 22,
                      color: color,
                      shadows: shadows,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: motionDuration,
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    fontSize: selected ? 11 : 10.6,
                    height: 1.1,
                    letterSpacing: selected ? 0.2 : 0.1,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: foreground,
                    shadows: shadows,
                  ),
                  child: Text(
                    widget.item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
