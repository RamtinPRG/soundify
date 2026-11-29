import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';
import 'package:soundify/core/widgets/soundify_pagination.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

Widget host(Widget child, {double scale = 1}) => MaterialApp(
  theme: SoundifyTheme.dark,
  home: Scaffold(
    body: Directionality(
      textDirection: TextDirection.rtl,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: SingleChildScrollView(
            child: SizedBox(width: 280, child: child),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  test('Metadata direction ignores leading digits and punctuation', () {
    const fallback = TextDirection.rtl;
    expect(
      metadataDirection('2026 — Yellow', fallback: fallback),
      TextDirection.ltr,
    );
    expect(
      metadataDirection('۱۲ — موسیقی', fallback: TextDirection.ltr),
      TextDirection.rtl,
    );
    expect(metadataDirection('... 42', fallback: fallback), fallback);
    expect(metadataDirection('Élan', fallback: fallback), TextDirection.ltr);
  });

  test('Persian digits are opt-in and preserve surrounding text', () {
    expect(toPersianDigits('صفحه 123 / 40'), 'صفحه ۱۲۳ / ۴۰');
    expect(toPersianDigits('۰۱۲۳۴۵۶۷۸۹'), '۰۱۲۳۴۵۶۷۸۹');
  });

  testWidgets('Latin metadata preserves RTL row alignment', (tester) async {
    await tester.pumpWidget(host(const SoundifyMetadataText('A long title')));
    final text = tester.widget<Text>(find.text('A long title'));
    expect(text.textDirection, TextDirection.ltr);
    expect(text.textAlign, TextAlign.right);
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('Metadata direction can be explicitly overridden', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SoundifyMetadataText('Music', textDirection: TextDirection.rtl),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Music')).textDirection,
      TextDirection.rtl,
    );
  });

  testWidgets('Section action wraps and remains usable at large text scale', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      host(
        SoundifySectionHeader(
          title: 'آهنگ‌های موردعلاقه',
          subtitle: 'مجموعه موسیقی شما',
          actionLabel: 'مشاهده همه',
          onAction: () => calls++,
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('مشاهده همه'));
    expect(calls, 1);
  });

  testWidgets('Error retry delegates to the caller', (tester) async {
    var calls = 0;
    await tester.pumpWidget(host(SoundifyErrorState(onRetry: () => calls++)));
    await tester.tap(find.text('تلاش مجدد'));
    expect(calls, 1);
  });

  testWidgets('Empty state without an action has no button', (tester) async {
    await tester.pumpWidget(host(const SoundifyEmptyState(title: 'خالی')));
    expect(find.text('خالی'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('Static skeleton has one accessible loading label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    try {
      await tester.pumpWidget(host(const SoundifyTrackListSkeleton(count: 2)));

      expect(find.byType(SoundifySkeleton), findsNWidgets(6));
      expect(find.bySemanticsLabel('در حال بارگذاری آهنگ‌ها'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'Pagination wraps, localizes page and disables unavailable actions',
    (tester) async {
      var next = 0;
      await tester.pumpWidget(
        host(
          SoundifyPagination(
            page: 1,
            onPrevious: () => fail('First page must not go backward'),
            onNext: () => next++,
          ),
          scale: 2,
        ),
      );
      expect(find.text('صفحه ۱'), findsOneWidget);
      expect(
        tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('صفحه بعد'));
      await tester.tap(find.text('صفحه بعد'));
      expect(next, 1);
    },
  );
}
