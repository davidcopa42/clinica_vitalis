// Hook PostToolUse: formatea con `dart format` el archivo .dart que Claude
// acaba de editar o crear.
//
// Claude Code le pasa por la entrada estándar un JSON con los datos de la
// herramienta usada. Este script nunca bloquea a Claude: si algo sale mal,
// termina sin error y el hook Stop lo detecta después.
import 'dart:convert';
import 'dart:io';

/// Carpetas con código generado que no se deben tocar.
const carpetasGeneradas = ['linux', 'macos', 'windows', 'build', '.dart_tool'];

Future<void> main() async {
  final ruta = await _leerRutaEditada();
  if (ruta == null || !ruta.endsWith('.dart')) return;
  if (_estaEnCarpetaGenerada(ruta)) return;
  if (!File(ruta).existsSync()) return;

  // runInShell hace falta en Windows, donde `dart` es un archivo .bat.
  await Process.run('dart', ['format', ruta], runInShell: true);
}

/// Devuelve la ruta del archivo editado, o null si no viene en la entrada.
Future<String?> _leerRutaEditada() async {
  try {
    final entrada = await stdin.transform(utf8.decoder).join();
    final datos = jsonDecode(entrada) as Map<String, dynamic>;
    final herramienta = datos['tool_input'] as Map<String, dynamic>?;
    return herramienta?['file_path'] as String?;
  } on FormatException {
    return null;
  }
}

bool _estaEnCarpetaGenerada(String ruta) {
  final partes = ruta.replaceAll(r'\', '/').split('/');
  return partes.any(carpetasGeneradas.contains);
}
