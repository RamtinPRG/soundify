import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';

/// A null check result is unknown, never a successful security check.
class SecurityStatusTile extends StatelessWidget {
  const SecurityStatusTile({
    super.key,
    required this.title,
    required this.detected,
    required this.detectedMessage,
    required this.normalMessage,
  });

  final String title;
  final bool? detected;
  final String detectedMessage;
  final String normalMessage;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = detected;
    return ListTile(
      leading: Icon(
        status == null
            ? Icons.help_outline
            : status
            ? Icons.warning_amber_rounded
            : Icons.check_circle_outline,
        color: status == null
            ? colors.onSurfaceVariant
            : status
            ? SoundifyColors.warning
            : SoundifyColors.success,
      ),
      title: Text(title),
      subtitle: Text(
        status == null
            ? 'وضعیت نامشخص'
            : status
            ? detectedMessage
            : normalMessage,
      ),
    );
  }
}
