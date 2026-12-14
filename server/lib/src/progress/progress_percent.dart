const _percentFactor = 100;

/// Avancement en pourcentage entier, ou `null` si rien n'est mesuré.
int? progressPercent(double? progress) {
  if (progress == null) {
    return null;
  }
  return (progress * _percentFactor).round();
}
