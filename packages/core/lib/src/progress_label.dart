const _percentFactor = 100;
const _noProgressLabel = '—';

/// Avancement affiché à l'utilisateur, par exemple « 42 % ».
String formatProgress(double? progress) {
  if (progress == null) {
    return _noProgressLabel;
  }
  final percent = (progress * _percentFactor).round();
  return '$percent %';
}
