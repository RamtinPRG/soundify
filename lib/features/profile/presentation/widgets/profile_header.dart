import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../../data/models/user_profile.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final avatar = user.avatarUri;
    final placeholder = Center(
      child: Icon(
        Icons.person_rounded,
        size: 44,
        color: colors.onPrimaryContainer,
      ),
    );
    final verification = user.isVerified;
    final verificationColor = verification == true
        ? SoundifyColors.success
        : verification == false
        ? SoundifyColors.warning
        : colors.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SoundifyShapes.xl),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.primaryContainer, colors.surfaceContainerHigh],
        ),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SoundifySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ExcludeSemantics(
                child: CircleAvatar(
                  key: const ValueKey('profile-avatar'),
                  radius: 40,
                  backgroundColor: colors.primaryContainer,
                  child: avatar == null
                      ? placeholder
                      : ClipOval(
                          child: Image.network(
                            avatar.toString(),
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                            frameBuilder:
                                (context, child, frame, synchronous) =>
                                    synchronous || frame != null
                                    ? child
                                    : placeholder,
                            errorBuilder: (context, error, stackTrace) =>
                                placeholder,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: SoundifySpacing.sm),
            SoundifyMetadataText(
              user.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: SoundifyTypography.pageTitle.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: SoundifySpacing.xxs),
            SoundifyMetadataText(
              '@${user.username}',
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: SoundifyTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: SoundifySpacing.sm),
            Center(
              child: Chip(
                avatar: Icon(
                  verification == true
                      ? Icons.verified_rounded
                      : Icons.info_outline,
                  color: verificationColor,
                  size: 18,
                ),
                label: Text(
                  verification == true
                      ? 'حساب تأیید شده'
                      : verification == false
                      ? 'حساب تأیید نشده'
                      : 'وضعیت تأیید نامشخص',
                  style: TextStyle(color: verificationColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
