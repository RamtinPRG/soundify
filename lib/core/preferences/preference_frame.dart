import 'package:material_ui/material_ui.dart';

import 'application_preferences.dart';

/// Add the app setting without ever overriding an OS accessibility request.
class SoundifyPreferenceFrame extends StatelessWidget {
  const SoundifyPreferenceFrame({
    super.key,
    required this.preferences,
    required this.child,
  });

  final ApplicationPreferences preferences;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    child: child,
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          disableAnimations:
              media.disableAnimations || preferences.reducedMotion,
        ),
        child: child!,
      );
    },
  );
}
