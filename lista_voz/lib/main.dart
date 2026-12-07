import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'comandos.dart';

void main() => runApp(const ListaVozApp());

class ListaVozApp extends StatelessWidget {
  const ListaVozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista por voz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const PantallaLista(),
    );
  }
}

class PantallaLista extends StatefulWidget {
  const PantallaLista({super.key});

  @override
  State<PantallaLista> createState() => _PantallaListaState();
}

class _PantallaListaState extends State<PantallaLista> {
  final SpeechToText _voz = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  final List<String> _elementos = [];
  int _contador = 0; // para numerar los elementos aunque se borren

  bool _disponible = false;
  bool _escuchando = false;
  String _motivoNoDisponible = 'Iniciando el reconocimiento de voz...';
  String _transcripcion = '';
  String _ultimaOrden = '-';

  // Ampliación: idiomas
  List<LocaleName> _idiomas = [];
  String _idioma = 'es_ES';

  @override
  void initState() {
    super.initState();
    _iniciarVoz();
  }

  Future<void> _iniciarVoz() async {
    bool ok = false;
    try {
      ok = await _voz.initialize(
        onStatus: _alCambiarEstado,
        onError: _alError,
      );
    } catch (_) {
      ok = false;
    }

    await _tts.setLanguage('es-ES');

    List<LocaleName> idiomas = [];
    if (ok) {
      idiomas = await _voz.locales();
    }

    if (!mounted) return;
    setState(() {
      _disponible = ok;
      _idiomas = idiomas;
      _motivoNoDisponible = ok
          ? ''
          : 'Micrófono no disponible: no hay permiso o el dispositivo no '
              'tiene servicio de voz. Puedes usar los botones.';
    });
  }

  void _alCambiarEstado(String estado) {
    if (!mounted) return;
    setState(() => _escuchando = estado == SpeechToText.listeningStatus);
  }

  void _alError(SpeechRecognitionError error) {
    if (!mounted) return;
    setState(() => _escuchando = false);
    if (error.errorMsg == 'error_permission' ||
        error.errorMsg == 'error_insufficient_permissions') {
      setState(() {
        _disponible = false;
        _motivoNoDisponible =
            'Sin permiso de micrófono. Actívalo en Ajustes o usa los botones.';
      });
    }
  }

  // ---------- Reconocimiento ----------

  Future<void> _pulsarMicrofono() async {
    if (_escuchando) {
      await _voz.stop();
      return;
    }
    await _tts.stop();
    setState(() => _transcripcion = '');
    await _voz.listen(
      onResult: _alResultado,
      localeId: _idioma,
      listenFor: const Duration(seconds: 5),
    );
    setState(() => _escuchando = true);
  }

  void _alResultado(SpeechRecognitionResult resultado) {
    setState(() => _transcripcion = resultado.recognizedWords);
    if (resultado.finalResult) {
      _ejecutar(interpretarComando(resultado.recognizedWords),
          oido: resultado.recognizedWords);
    }
  }

  // ---------- Acciones (voz y botones usan las mismas) ----------

  void _ejecutar(Comando comando, {String? oido}) {
    setState(() => _ultimaOrden = comando.name);
    switch (comando) {
      case Comando.anadir:
        _anadir();
      case Comando.borrar:
        _borrar();
      case Comando.leer:
        _leer();
      case Comando.ayuda:
        _hablar('Puedes decir: añadir, borrar, leer o ayuda.');
      case Comando.desconocido:
        final texto = (oido == null || oido.isEmpty) ? '...' : oido;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(
                'No he entendido «$texto». Di «ayuda» para oír las órdenes'),
          ));
        _hablar('No te he entendido');
    }
  }

  void _anadir() {
    _contador++;
    setState(() => _elementos.add('Elemento $_contador'));
    _hablar('Añadido el elemento $_contador');
  }

  void _borrar() {
    if (_elementos.isEmpty) {
      _hablar('La lista está vacía');
      return;
    }
    final borrado = _elementos.removeLast();
    setState(() {});
    _hablar('Borrado el ${borrado.toLowerCase()}');
  }

  void _leer() {
    final n = _elementos.length;
    _hablar(n == 1 ? 'Hay 1 elemento' : 'Hay $n elementos');
  }

  Future<void> _hablar(String texto) async {
    await _tts.stop();
    await _tts.speak(texto);
  }

  Future<void> _cambiarIdioma(String? id) async {
    if (id == null) return;
    setState(() => _idioma = id);
    // speech_to_text usa es_ES y flutter_tts es-ES
    await _tts.setLanguage(id.replaceAll('_', '-'));
  }

  @override
  void dispose() {
    _voz.stop();
    _voz.cancel();
    _tts.stop();
    super.dispose();
  }

  // ---------- Interfaz ----------

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista por voz'),
        actions: [
          IconButton(
            tooltip: 'Ayuda: oír las órdenes disponibles',
            icon: const Icon(Icons.help_outline),
            onPressed: () => _ejecutar(Comando.ayuda),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_idiomas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: DropdownMenu<String>(
                initialSelection: _idioma,
                label: const Text('Idioma'),
                onSelected: _cambiarIdioma,
                dropdownMenuEntries: [
                  for (final l in _idiomas)
                    DropdownMenuEntry(value: l.localeId, label: l.name),
                ],
              ),
            ),
          Expanded(
            child: _elementos.isEmpty
                ? const Center(child: Text('La lista está vacía'))
                : ListView.builder(
                    itemCount: _elementos.length,
                    itemBuilder: (_, i) => ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(_elementos[i]),
                    ),
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  _escuchando
                      ? 'Escuchando... $_transcripcion'
                      : 'Oído: ${_transcripcion.isEmpty ? '-' : _transcripcion}',
                  textAlign: TextAlign.center,
                ),
                Text('Última orden: $_ultimaOrden',
                    style: Theme.of(context).textTheme.bodySmall),
                if (!_disponible)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_motivoNoDisponible,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colores.error)),
                  ),
                const SizedBox(height: 12),
                IconButton.filled(
                  iconSize: 36,
                  tooltip: !_disponible
                      ? 'Micrófono no disponible'
                      : _escuchando
                          ? 'Dejar de escuchar'
                          : 'Pulsa y di una orden',
                  style: IconButton.styleFrom(
                    backgroundColor:
                        _escuchando ? Colors.red : colores.primary,
                  ),
                  icon: Icon(_escuchando ? Icons.mic : Icons.mic_none),
                  onPressed: _disponible ? _pulsarMicrofono : null,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _ejecutar(Comando.anadir),
                      icon: const Icon(Icons.add),
                      label: const Text('Añadir'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _ejecutar(Comando.borrar),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Borrar'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _ejecutar(Comando.leer),
                      icon: const Icon(Icons.record_voice_over),
                      label: const Text('Leer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
