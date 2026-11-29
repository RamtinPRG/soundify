import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';

void main() {
  testWidgets('Skeleton reveal settles and keeps its geometry', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SoundifySkeleton(width: 80, height: 20)),
      ),
    );
    final skeleton = find.byType(SoundifySkeleton);
    expect(tester.getSize(skeleton), const Size(80, 20));
    expect(find.byType(TweenAnimationBuilder<Color?>), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.getSize(skeleton), const Size(80, 20));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(SoundifyMotion.skeletonReveal, const Duration(milliseconds: 600));
  });

  testWidgets('Reduced motion and disabled ticker use a static skeleton', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: TickerMode(
                enabled: reduced,
                child: const SoundifySkeleton(height: 20),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(TweenAnimationBuilder<Color?>), findsNothing);
    }
  });
}
