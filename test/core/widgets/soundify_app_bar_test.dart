import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_forward_chevron.dart';

void main() {
  testWidgets('Browsing header uses theme and preserves action callback', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: SoundifyTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            appBar: SoundifyAppBar(
              context: context,
              title: 'Soundify',
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  tooltip: 'Profile',
                  onPressed: () => taps++,
                  icon: const Icon(Icons.account_circle_outlined),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final bar = tester.widget<SoundifyAppBar>(find.byType(SoundifyAppBar));
    expect(bar.preferredSize.height, SoundifySizing.appBarHeight);
    expect(bar.titleTextStyle!.fontFamily, 'Vazirmatn');
    expect(find.byType(BackButton), findsNothing);
    await tester.tap(find.byTooltip('Profile'));
    expect(taps, 1);
  });

  testWidgets('Header grows with text scaling and keeps bottom widget', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SoundifyTheme.dark,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Builder(
            builder: (context) => Scaffold(
              appBar: SoundifyAppBar(
                context: context,
                title: 'کتابخانه',
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(24),
                  child: SizedBox(height: 24),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final bar = tester.widget<SoundifyAppBar>(find.byType(SoundifyAppBar));
    expect(bar.preferredSize.height, greaterThan(56 + 24));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Detail header preserves automatic back navigation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SoundifyTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    appBar: SoundifyAppBar(context: context, title: 'Details'),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('Forward chevron follows layout direction', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: const SoundifyForwardChevron(),
        ),
      );
      expect(
        find.byIcon(
          direction == TextDirection.rtl
              ? Icons.chevron_left_rounded
              : Icons.chevron_right_rounded,
        ),
        findsOneWidget,
      );
    }
  });
}
