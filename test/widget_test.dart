import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:seedscan2/pages/Instructions.dart';
import 'package:seedscan2/pages/aboutApp.dart';
import 'package:seedscan2/pages/app_descriptions.dart';
import 'package:seedscan2/pages/calculatorPage.dart';
import 'package:seedscan2/pages/detectionPages/history_tab.dart';
import 'package:seedscan2/pages/detectionPages/liveStreamOptions.dart';
import 'package:seedscan2/pages/faq.dart';
import 'package:seedscan2/pages/homePage.dart';
import 'package:seedscan2/pages/homescreen.dart';
import 'package:seedscan2/pages/tips.dart';
import 'package:seedscan2/settings/app_settings.dart';
import 'package:seedscan2/theme/app_theme.dart';

/// Sizes and text scales used by real phones (small, standard, large) plus
/// accessibility text settings. The test fails on any RenderFlex/overflow
/// exception raised while the page is laid out.
const _sizes = <Size>[
  Size(320, 640),
  Size(360, 780),
  Size(412, 915),
  Size(780, 360),
  Size(915, 412),
];
const _textScales = <double>[1.0, 1.3, 1.6, 2.0];

Widget _app(Widget page, {double textScale = 1.0}) {
  return ChangeNotifierProvider<AppSettings>(
    create: (_) => AppSettings(),
    child: MaterialApp(
      theme: buildAppTheme(brightness: Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      // Tab bodies are normally hosted by Homepage's Scaffold; provide the same
      // Material ancestor so widgets such as TextField can be laid out directly.
      home: Scaffold(body: page),
    ),
  );
}

void _configureView(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  tester.view.padding = FakeViewPadding.zero;
  tester.view.viewPadding = FakeViewPadding.zero;
  tester.view.viewInsets = FakeViewPadding.zero;
  addTearDown(tester.view.reset);
}

Future<void> _pumpAndCheck(
  WidgetTester tester,
  Widget page, {
  required String name,
  double textScale = 1.0,
  Size size = const Size(412, 915),
}) async {
  _configureView(tester, size);

  await tester.pumpWidget(_app(page, textScale: textScale));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));

  final errors = <Object>[];
  Object? error;
  while ((error = tester.takeException()) != null) {
    errors.add(error!);
  }
  expect(
    errors,
    isEmpty,
    reason: '$name at ${size.width.toInt()}x${size.height.toInt()} '
        'with text scale $textScale raised: ${errors.join('\n')}',
  );
}

void main() {
  final pages = <String, Widget>{
    'Home tab': const HomeWidget(),
    'Settings tab': const AppDescriptions(),
    'Calculator tab': const CalculatorPage(),
    'Scan tab': const LiveStreamOptions(),
    'History tab': const HistoryTab(),
    'Tips': const TipsPage(),
    'FAQ': const FAQPage(),
    'About App': const AboutApp(),
    'User Manual': const HelpFeedback(),
  };

  for (final entry in pages.entries) {
    for (final size in _sizes) {
      for (final scale in _textScales) {
        testWidgets(
          '${entry.key} lays out on ${size.width.toInt()}x${size.height.toInt()} '
          'at text scale $scale',
          (tester) => _pumpAndCheck(
            tester,
            entry.value,
            name: entry.key,
            textScale: scale,
            size: size,
          ),
        );
      }
    }
  }

  testWidgets('Calculator result row handles long values at large text',
      (tester) async {
    _configureView(tester, const Size(320, 640));

    await tester.pumpWidget(
      _app(const CalculatorPage(), textScale: 2.0),
    );
    await tester.pump();

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '123456789012345');
    await tester.ensureVisible(find.text('Calculate Harvest'));
    await tester.tap(find.text('Calculate Harvest'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
  });

  testWidgets('Calculator help dialog is scrollable at large text',
      (tester) async {
    _configureView(tester, const Size(320, 640));

    await tester.pumpWidget(
      _app(const CalculatorPage(), textScale: 2.0),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.info_outline_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in _sizes) {
    testWidgets(
      'Bottom navigation tabs lay out on ${size.width.toInt()}x${size.height.toInt()} '
      'at text scale 2.0',
      (tester) async {
        _configureView(tester, size);

        await tester.pumpWidget(
          _app(const Homepage(), textScale: 2.0),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);

        for (final label in const ['History', 'Scan', 'Calc', 'Settings']) {
          await tester.tap(find.text(label).first);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(
            tester.takeException(),
            isNull,
            reason: 'Switching to $label at ${size.width.toInt()}x'
                '${size.height.toInt()} with text scale 2.0 overflowed.',
          );
        }
      },
    );
  }
}
