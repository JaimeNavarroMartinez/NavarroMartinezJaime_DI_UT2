import 'package:flutter_test/flutter_test.dart';
import 'package:lista_voz/comandos.dart';

void main() {
  group('interpretarComando', () {
    test('no distingue mayúsculas ni tildes', () {
      expect(interpretarComando('Añade'), Comando.anadir);
      expect(interpretarComando('anade'), Comando.anadir);
      expect(interpretarComando('AÑADIR'), Comando.anadir);
    });

    test('acepta los sinónimos de añadir', () {
      expect(interpretarComando('nuevo'), Comando.anadir);
      expect(interpretarComando('crear'), Comando.anadir);
    });

    test('acepta los sinónimos de borrar', () {
      for (final t in ['borrar', 'Borra', 'eliminar', 'QUITAR']) {
        expect(interpretarComando(t), Comando.borrar, reason: t);
      }
    });

    test('acepta los sinónimos de leer', () {
      for (final t in ['leer', 'lee', '¿Cuántos?', 'lista']) {
        expect(interpretarComando(t), Comando.leer, reason: t);
      }
    });

    test('acepta los sinónimos de ayuda', () {
      expect(interpretarComando('ayuda'), Comando.ayuda);
      expect(interpretarComando('Comandos'), Comando.ayuda);
    });

    test('reconoce la orden dentro de una frase', () {
      expect(interpretarComando('por favor añade uno'), Comando.anadir);
      expect(interpretarComando('quiero que borres... no, borra el último'),
          Comando.borrar);
      expect(interpretarComando('¿cuántos elementos hay?'), Comando.leer);
    });

    test('texto vacío o sin orden es desconocido', () {
      expect(interpretarComando(''), Comando.desconocido);
      expect(interpretarComando('   '), Comando.desconocido);
      expect(interpretarComando('hola'), Comando.desconocido);
    });

    test('no confunde palabras que solo contienen la orden', () {
      // «listado» no es exactamente «lista»
      expect(interpretarComando('listado'), Comando.desconocido);
    });
  });
}
