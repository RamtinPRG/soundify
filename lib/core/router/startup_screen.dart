import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/widgets/soundify_logo.dart';

class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14141C),
      body: SafeArea(
        child: Stack(
          children: [
            const Center(child: SoundifyLogo(size: 180, showTagline: true)),

            Positioned(
              bottom: 48,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 64,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: const Color(0xFF34323E),
                    color: const Color(0xFFA99AF5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
