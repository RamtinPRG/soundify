import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/design_system/system_ui.dart';
import 'package:soundify/core/widgets/soundify_system_frame.dart';

void main() {
  const probeKey = ValueKey('safe-content');

  Widget host(MediaQueryData data, Widget child) => MediaQuery(
    data: data,
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: SoundifySystemFrame(child: child),
    ),
  );

  testWidgets('Side and bottom insets are consumed exactly once', (
    tester,
  ) async {
    late EdgeInsets remaining;
    await tester.pumpWidget(
      host(
        const MediaQueryData(
          padding: EdgeInsets.fromLTRB(24, 32, 16, 28),
          viewPadding: EdgeInsets.fromLTRB(24, 32, 16, 28),
        ),
        Builder(
          builder: (context) {
            remaining = MediaQuery.paddingOf(context);
            return const SafeArea(child: SizedBox.expand(key: probeKey));
          },
        ),
      ),
    );

    final frame = tester.getRect(find.byType(SoundifySystemFrame));
    final content = tester.getRect(find.byKey(probeKey));
    expect(remaining, const EdgeInsets.only(top: 32));
    expect(content.left, frame.left + 24);
    expect(content.right, frame.right - 16);
    expect(content.top, frame.top + 32);
    expect(content.bottom, frame.bottom - 28);
  });

  testWidgets('Keyboard insets are preserved without extra bottom padding', (
    tester,
  ) async {
    late EdgeInsets keyboardInsets;
    late EdgeInsets remaining;
    await tester.pumpWidget(
      host(
        const MediaQueryData(
          padding: EdgeInsets.only(top: 24),
          viewPadding: EdgeInsets.only(top: 24, bottom: 28),
          viewInsets: EdgeInsets.only(bottom: 250),
        ),
        Builder(
          builder: (context) {
            keyboardInsets = MediaQuery.viewInsetsOf(context);
            remaining = MediaQuery.paddingOf(context);
            return const SizedBox.expand(key: probeKey);
          },
        ),
      ),
    );

    expect(keyboardInsets.bottom, 250);
    expect(remaining.bottom, 0);
    expect(
      tester.getRect(find.byKey(probeKey)).bottom,
      tester.getRect(find.byType(SoundifySystemFrame)).bottom,
    );
  });

  testWidgets('Root frame and app bars use consistent system overlay style', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const MediaQueryData(), const SizedBox.expand()),
    );
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
    );
    final style = region.value;
    expect(style, SoundifySystemUi.overlayStyle);
    expect(SoundifyTheme.dark.appBarTheme.systemOverlayStyle, style);
    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarContrastEnforced, isTrue);
  });
}
