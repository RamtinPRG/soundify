import 'package:material_ui/material_ui.dart';

import '../design_system/text_formatters.dart';

/// Keep the row's alignment while resolving the paragraph's own direction.
/// In RTL layouts, Latin titles still align to the right, but truncate at
/// their logical end instead of losing their first characters.
class SoundifyMetadataText extends StatelessWidget {
  const SoundifyMetadataText(
    this.data, {
    super.key,
    this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.textDirection,
    this.textAlign,
  });

  final String data;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;
  final TextDirection? textDirection;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final layoutDirection = Directionality.of(context);
    return Text(
      data,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textDirection:
          textDirection ?? metadataDirection(data, fallback: layoutDirection),
      textAlign:
          textAlign ??
          (layoutDirection == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left),
    );
  }
}
