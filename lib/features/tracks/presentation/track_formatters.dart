String formatTrackDuration(int? seconds) {
  if (seconds == null || seconds < 0) {
    return '--:--';
  }

  final minutes = seconds ~/ 60;
  final remainingSeconds = seconds % 60;

  return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
}
