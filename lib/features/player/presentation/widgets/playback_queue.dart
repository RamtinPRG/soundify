import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';

import '../../../tracks/presentation/widgets/soundify_track_tile.dart';
import '../../data/playback_controller.dart';

/// Slivers belonging to the player's existing scroll view. The controller owns
/// queue order and playback; only history visibility is local UI state.
class PlaybackQueue extends StatefulWidget {
  const PlaybackQueue({
    super.key,
    required this.controller,
    required this.headerKey,
    required this.onShowPlayer,
  });

  final PlaybackController controller;
  final GlobalKey headerKey;
  final VoidCallback onShowPlayer;

  @override
  State<PlaybackQueue> createState() => _PlaybackQueueState();
}

class _PlaybackQueueState extends State<PlaybackQueue> {
  bool _showHistory = false;

  Widget _section(String title, {String? count}) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: SoundifySpacing.sm),
      child: Semantics(
        header: true,
        child: Text(
          count == null ? title : '$title · $count',
          style: SoundifyTypography.title.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );

  Widget _tile(int index, {required bool selected}) {
    final controller = widget.controller;
    return SoundifyTrackTile(
      key: ValueKey('queue-item-$index'),
      track: controller.queue[index],
      selected: selected,
      isPlaying: selected && controller.isPlaying,
      onTap: controller.isBusy
          ? null
          : () => unawaited(controller.jumpTo(index)),
    );
  }

  Widget _range(int start, int end) => SliverList.builder(
    itemCount: end - start,
    itemBuilder: (context, index) => _tile(start + index, selected: false),
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final length = controller.queue.length;
    final index = controller.currentIndex;
    if (index == null || index < 0 || index >= length) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final upcoming = length - index - 1;
    String digits(int value) => toPersianDigits(value.toString());

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        SoundifySpacing.md,
        0,
        SoundifySpacing.md,
        SoundifySpacing.lg,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              key: widget.headerKey,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Divider(),
                const SizedBox(height: SoundifySpacing.md),
                SoundifySectionHeader(
                  title: 'صف پخش',
                  subtitle: '${digits(index + 1)} از ${digits(length)}',
                  actionLabel: 'بازگشت به پخش',
                  onAction: widget.onShowPlayer,
                ),
              ],
            ),
          ),
          if (index > 0) ...[
            SliverToBoxAdapter(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('queue-history-toggle'),
                  onPressed: () => setState(() => _showHistory = !_showHistory),
                  icon: Icon(
                    _showHistory ? Icons.expand_less : Icons.expand_more,
                  ),
                  label: Text(
                    _showHistory
                        ? 'پنهان کردن آهنگ‌های قبلی (${digits(index)})'
                        : 'نمایش آهنگ‌های قبلی (${digits(index)})',
                  ),
                ),
              ),
            ),
            if (_showHistory) _range(0, index),
          ],
          _section('آهنگ فعلی'),
          SliverToBoxAdapter(child: _tile(index, selected: true)),
          _section('در ادامه', count: digits(upcoming)),
          if (upcoming > 0)
            _range(index + 1, length)
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(SoundifySpacing.sm),
                child: Text(
                  'آهنگ دیگری در صف پخش نیست',
                  style: SoundifyTypography.bodySmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
