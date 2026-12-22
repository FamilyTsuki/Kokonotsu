import 'package:material_ui/material_ui.dart';

const _atlasAsset = 'assets/forest/galets.webp';
const _smallestScale = 0.71;
const _growth = 0.32;
const _quarter = 0.5;

/// Les quatre jardins de la planche de galets, dans l'ordre de la planche.
enum PebbleGarden {
  poppy(Alignment.topLeft),
  mushrooms(Alignment.topRight),
  seedling(Alignment.bottomLeft),
  bonsai(Alignment.bottomRight);

  const PebbleGarden(this.corner);

  /// Coin de la planche où se trouve ce jardin.
  final Alignment corner;

  /// Jardin d'un projet, toujours le même pour un même identifiant. Seul un
  /// projet fini fleurit en bonsaï.
  static PebbleGarden forProject(String projectId, double? progress) {
    if (progress == 1) {
      return bonsai;
    }
    const growing = [poppy, mushrooms, seedling];
    var sum = 0;
    for (final codeUnit in projectId.codeUnits) {
      sum += codeUnit;
    }
    return growing[sum % growing.length];
  }
}

/// Galet moussu d'un projet, qui grandit avec son avancement.
class Pebble extends StatelessWidget {
  const Pebble({
    super.key,
    required this.garden,
    required this.progress,
    required this.size,
  });

  final PebbleGarden garden;

  /// Avancement entre 0 et 1, ou `null` si le projet n'en a pas.
  final double? progress;

  /// Taille du galet quand le projet est fini.
  final double size;

  @override
  Widget build(BuildContext context) {
    final drawnSize = size * _scale();
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: SizedBox.square(
          dimension: drawnSize,
          child: ClipRect(
            child: OverflowBox(
              alignment: garden.corner,
              maxWidth: drawnSize / _quarter,
              maxHeight: drawnSize / _quarter,
              child: Image.asset(
                _atlasAsset,
                width: drawnSize / _quarter,
                height: drawnSize / _quarter,
                fit: BoxFit.fill,
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _scale() {
    final value = progress;
    if (value == null) {
      return _smallestScale;
    }
    return (_smallestScale + _growth * value) / (_smallestScale + _growth);
  }
}
