import 'package:flutter_test/flutter_test.dart';
import 'package:notas_gestos/detector_agitado.dart';

void main() {
  final t0 = DateTime(2026, 1, 1, 12, 0, 0);

  test('en reposo no detecta nada', () {
    final d = DetectorAgitado();
    expect(d.procesar(0, 0, 0, t0), isFalse);
    expect(d.procesar(0.3, -0.2, 0.5, t0), isFalse);
  });

  test('una aceleración por encima del umbral es una sacudida', () {
    final d = DetectorAgitado();
    // módulo = √(12² + 9² + 0²) = 15.0 -> no supera 15
    expect(d.procesar(12, 9, 0, t0), isFalse);
    // módulo = √(12² + 12² + 0²) ≈ 16.97
    expect(d.procesar(12, 12, 0, t0), isTrue);
  });

  test('una segunda sacudida dentro de la pausa se ignora', () {
    final d = DetectorAgitado();
    expect(d.procesar(20, 0, 0, t0), isTrue);
    expect(
        d.procesar(20, 0, 0, t0.add(const Duration(milliseconds: 500))),
        isFalse);
    expect(
        d.procesar(20, 0, 0, t0.add(const Duration(milliseconds: 999))),
        isFalse);
  });

  test('una sacudida pasada la pausa se vuelve a detectar', () {
    final d = DetectorAgitado();
    expect(d.procesar(20, 0, 0, t0), isTrue);
    expect(d.procesar(20, 0, 0, t0.add(const Duration(seconds: 1))), isTrue);
  });

  test('respeta un umbral y una pausa personalizados', () {
    final d = DetectorAgitado(
        umbral: 25, pausa: const Duration(milliseconds: 200));
    expect(d.procesar(20, 0, 0, t0), isFalse);
    expect(d.procesar(0, 0, 26, t0), isTrue);
    expect(
        d.procesar(0, 0, 26, t0.add(const Duration(milliseconds: 250))),
        isTrue);
  });
}
