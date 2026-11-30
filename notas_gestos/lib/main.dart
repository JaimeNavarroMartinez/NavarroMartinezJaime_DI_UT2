import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'detector_agitado.dart';

void main() => runApp(const NotasGestosApp());

class NotasGestosApp extends StatelessWidget {
  const NotasGestosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas con gestos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const PantallaNotas(),
    );
  }
}

/// Cada nota lleva un id para que la Key del Dismissible sea única.
class Nota {
  final int id;
  final String texto;
  const Nota(this.id, this.texto);
}

class PantallaNotas extends StatefulWidget {
  const PantallaNotas({super.key});

  @override
  State<PantallaNotas> createState() => _PantallaNotasState();
}

class _PantallaNotasState extends State<PantallaNotas> {
  final List<Nota> _notas = [];
  final TextEditingController _campo = TextEditingController();
  final DetectorAgitado _detector = DetectorAgitado();
  int _siguienteId = 0;

  // Última nota borrada y su posición, para poder deshacer
  Nota? _borrada;
  int? _posicionBorrada;

  bool _agitarActivo = true;
  bool _hayAcelerometro = true;
  StreamSubscription<UserAccelerometerEvent>? _suscripcion;

  @override
  void initState() {
    super.initState();
    _escucharSensor();
  }

  // ---------- Sensor ----------

  void _escucharSensor() {
    _suscripcion?.cancel();
    _suscripcion = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(
      (e) {
        if (_detector.procesar(e.x, e.y, e.z, DateTime.now())) {
          _alAgitar();
        }
      },
      onError: (Object _) => _sinSensor(),
      cancelOnError: true,
    );
  }

  void _pararSensor() {
    _suscripcion?.cancel();
    _suscripcion = null;
  }

  void _sinSensor() {
    _pararSensor();
    if (!mounted) return;
    setState(() {
      _hayAcelerometro = false;
      _agitarActivo = false;
    });
    _avisar('Este dispositivo no tiene acelerómetro');
  }

  void _cambiarAgitar(bool valor) {
    setState(() => _agitarActivo = valor);
    valor ? _escucharSensor() : _pararSensor();
  }

  void _alAgitar() {
    // Si no hay nada que deshacer, la sacudida no hace nada
    if (_borrada == null) return;
    _restaurar();
    _avisar('Nota recuperada al agitar');
  }

  // ---------- Notas ----------

  void _anadir() {
    final texto = _campo.text.trim();
    if (texto.isEmpty) return;
    setState(() => _notas.insert(0, Nota(_siguienteId++, texto)));
    _campo.clear();
  }

  void _borrar(int indice) {
    setState(() {
      _borrada = _notas.removeAt(indice);
      _posicionBorrada = indice;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Nota borrada'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {
            if (_borrada != null) _restaurar();
          },
        ),
      ));
  }

  void _restaurar() {
    final nota = _borrada!;
    // Por si la lista ha cambiado desde que se borró
    final posicion = _posicionBorrada!.clamp(0, _notas.length);
    setState(() {
      _notas.insert(posicion, nota);
      _borrada = null;
      _posicionBorrada = null;
    });
  }

  void _avisar(String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  void dispose() {
    _pararSensor();
    _campo.dispose();
    super.dispose();
  }

  // ---------- Interfaz ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notas'),
        actions: [
          Tooltip(
            message: _agitarActivo
                ? 'Agitar para deshacer está activado: agita el móvil para '
                    'recuperar la última nota borrada'
                : 'Agitar para deshacer está desactivado',
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Icon(
                _agitarActivo ? Icons.vibration : Icons.mobile_off,
                color: _agitarActivo ? Colors.teal : Colors.grey,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Agitar para deshacer'),
            subtitle: Text(_hayAcelerometro
                ? 'Agita el móvil para recuperar la última nota borrada'
                : 'Este dispositivo no tiene acelerómetro'),
            value: _agitarActivo,
            onChanged: _hayAcelerometro ? _cambiarAgitar : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _campo,
                    decoration: const InputDecoration(
                      labelText: 'Nueva nota',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _anadir(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Añadir nota',
                  icon: const Icon(Icons.add),
                  onPressed: _anadir,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _notas.isEmpty
                ? const Center(child: Text('No hay notas'))
                : ListView.builder(
                    itemCount: _notas.length,
                    itemBuilder: (_, i) {
                      final nota = _notas[i];
                      return Dismissible(
                        key: ValueKey(nota.id),
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 16),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _borrar(i),
                        child: ListTile(
                          title: Text(nota.texto),
                          trailing: IconButton(
                            tooltip: 'Borrar nota',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _borrar(i),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
