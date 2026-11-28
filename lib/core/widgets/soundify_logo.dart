import 'package:material_ui/material_ui.dart';

class SoundifyLogo extends StatelessWidget {
  const SoundifyLogo({
    super.key,
    this.size = 120,
    this.showName = true,
    this.showTagline = false,
  });

  final double size;
  final bool showName;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/branding/logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          semanticLabel: 'Soundify',
        ),

        if (showName)
          Text(
            'Soundify',
            textDirection: TextDirection.ltr,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: const Color(0xFFF5F3FF),
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),

        if (showTagline) ...[
          const SizedBox(height: 8),

          Text(
            'موسیقی، همیشه همراه تو',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: const Color(0xFFB4B0C3),
            ),
          ),
        ],
      ],
    );
  }
}
