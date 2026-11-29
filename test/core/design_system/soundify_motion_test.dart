import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';

void main() {
  testWidgets('Motion roles honor reduced motion', (tester) async {
    for (final reduced in [false, true]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Builder(
            builder: (context) {
              final style = SoundifyMotion.overlayStyleOf(context);
              expect(
                style.duration,
                reduced ? Duration.zero : SoundifyMotion.overlayEnter,
              );
              expect(
                style.reverseDuration,
                reduced ? Duration.zero : SoundifyMotion.overlayExit,
              );
              expect(
                SoundifyMotion.durationOf(
                  context,
                  SoundifyMotion.artworkReveal,
                ),
                reduced ? Duration.zero : SoundifyMotion.artworkReveal,
              );
              return const SizedBox();
            },
          ),
        ),
      );
    }
  });
}
