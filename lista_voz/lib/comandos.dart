/// Órdenes que entiende la app.
enum Comando { anadir, borrar, leer, ayuda, desconocido }

const Map<Comando, Set<String>> _sinonimos = {
  Comando.anadir: {'anadir', 'anade', 'nuevo', 'crear'},
  Comando.borrar: {'borrar', 'borra', 'eliminar', 'quitar'},
  Comando.leer: {'leer', 'lee', 'cuantos', 'lista'},
  Comando.ayuda: {'ayuda', 'comandos'},
};

/// Pasa a minúsculas y quita tildes, diéresis y la ñ.
String normalizar(String texto) {
  const conTilde = 'áéíóúüàèìòùñ';
  const sinTilde = 'aeiouuaeioun';
  final buffer = StringBuffer();
  for (final c in texto.toLowerCase().split('')) {
    final i = conTilde.indexOf(c);
    buffer.write(i >= 0 ? sinTilde[i] : c);
  }
  return buffer.toString();
}

/// Busca la primera palabra de la frase que sea una orden conocida.
Comando interpretarComando(String texto) {
  final palabras = normalizar(texto)
      .split(RegExp(r'[^a-z0-9]+'))
      .where((p) => p.isNotEmpty);
  for (final palabra in palabras) {
    for (final entrada in _sinonimos.entries) {
      if (entrada.value.contains(palabra)) return entrada.key;
    }
  }
  return Comando.desconocido;
}
