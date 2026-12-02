import 'dart:math';

/// Detecta una sacudida a partir de las lecturas del acelerómetro.
/// No depende de Flutter, así que se puede probar con tests normales.
class DetectorAgitado {
  /// Aceleración mínima (m/s²) para contar como sacudida.
  final double umbral;

  /// Tiempo que se ignoran las lecturas después de una sacudida.
  final Duration pausa;

  DateTime? _ultimaSacudida;

  DetectorAgitado({
    this.umbral = 15,
    this.pausa = const Duration(seconds: 1),
  });

  /// Devuelve true si la lectura es una sacudida nueva.
  bool procesar(double x, double y, double z, DateTime instante) {
    final ultima = _ultimaSacudida;
    if (ultima != null && instante.difference(ultima) < pausa) {
      return false;
    }

    final modulo = sqrt(x * x + y * y + z * z);
    if (modulo > umbral) {
      _ultimaSacudida = instante;
      return true;
    }
    return false;
  }
}
