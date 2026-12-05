import 'package:material_ui/material_ui.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class HomeWidget extends StatelessWidget {
  const HomeWidget({super.key});

  static const List<_CornInfo> _cornTypes = [
    _CornInfo(
      title: 'Sweet Corn',
      imagePath: 'assets/images/sweetCorn.jpg',
      description:
          'Sweet corn has long, yellow ears with bright green husks. It is juicy and naturally sweet, commonly boiled, grilled, or added to soups and desserts like mais con yelo and corn pudding.',
      accent: Color(0xFFF2C94C),
    ),
    _CornInfo(
      title: 'Wild Violet Corn',
      imagePath: 'assets/images/wildVioletCorn.jpg',
      description:
          'Wild violet corn is a rare variety with mixed white and purple kernels. It is sticky, waxy, and slightly sweet when harvested, and is often enjoyed boiled or roasted.',
      accent: Color(0xFF8E6AC8),
    ),
    _CornInfo(
      title: 'White Lagkitan',
      imagePath: 'assets/images/whiteLagkitan.jpg',
      description:
          'White lagkitan (glutinous corn) is one of the most common local varieties. It is widely used for kakanin, binatog, kornik, and can also be ground into cornmeal or grits.',
      accent: Color(0xFF7CB342),
    ),
    _CornInfo(
      title: 'Visayan White Corn',
      imagePath: 'assets/images/visayanWhiteCorn.png',
      description:
          'Visayan white corn (tinigib) is common in Cebu and nearby regions. It has a low glycemic profile and is often used as a rice substitute or in dishes like maja blanca and suam na mais.',
      accent: Color(0xFF4DB6AC),
    ),
    _CornInfo(
      title: 'Purple Corn',
      imagePath: 'assets/images/purpleCorn.jpg',
      description:
          'Purple corn is known for its deep color and antioxidant content. When harvested it is sticky and sweet, and it is often used for coloring and drinks such as chicha morada.',
      accent: Color(0xFF7E57C2),
    ),
    _CornInfo(
      title: 'Young Corn',
      imagePath: 'assets/images/youngCorn.jpg',
      description:
          'Young corn is harvested early while kernels are tender. Its mild sweetness and crisp texture make it ideal for chop suey, stir-fries, soups, and simple buttered sides.',
      accent: Color(0xFF9CCC65),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Give the hero overlay more room when accessibility text is enlarged.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final heroHeight =
        220 + (textScale - 1).clamp(0.0, 1.5).toDouble() * 40;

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
              padding: EdgeInsets.zero,
              borderRadius: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    child: Stack(
                      children: [
                        Image.asset(
                          'assets/images/pic1.png',
                          height: heroHeight,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.55),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 18,
                          right: 18,
                          bottom: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const InfoPill(
                                label: 'Corn knowledge hub',
                                icon: Icons.auto_awesome_rounded,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Discover local corn varieties',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      'Corn is one of the Philippines’ most important staple crops. While much of the harvest supports livestock and industry, many local varieties also play a big role in Filipino food and farming traditions.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: isDark ? AppColors.textOnDarkMuted : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionTitle(
              title: 'Corn varieties',
              subtitle: 'A quick guide to the kinds of corn featured in the app.',
            ),
            const SizedBox(height: 14),
            ..._cornTypes.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CornTypeCard(info: item),
                )),
          ],
        ),
      ),
    );
  }
}

class _CornTypeCard extends StatelessWidget {
  const _CornTypeCard({required this.info});
  final _CornInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GlassPanel(
      padding: const EdgeInsets.all(12),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              info.imagePath,
              height: 190,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: info.accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(info.title, style: theme.textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            info.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? AppColors.textOnDarkMuted : AppColors.textSecondary,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _CornInfo {
  const _CornInfo({
    required this.title,
    required this.imagePath,
    required this.description,
    required this.accent,
  });

  final String title;
  final String imagePath;
  final String description;
  final Color accent;
}
