// Hook PostToolUse: formatea con `dart format` el archivo .dart que Claude
// acaba de editar o crear.
//
// Claude Code le pasa por la entrada estándar un JSON con los datos de la
// herramienta usada. Este script nunca bloquea a Claude: si algo sale mal,
// termina sin error y el hook Stop lo detecta después.
import 'dart:convert';
import 'dart:io';

/// Carpetas de la raíz del proyecto con código generado que no se toca.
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
    // Con un patrón, un JSON con otra forma no lanza error: no coincide.
    if (jsonDecode(entrada)
        case {
          'tool_input': {'file_path': final String ruta},
        }) {
      return ruta;
    }
    return null;
  } on FormatException {
    return null;
  }
}

/// Indica si la ruta está dentro de una carpeta generada de la raíz del
/// proyecto. Solo mira la primera carpeta, así `lib/ui/windows/` no cuenta.
bool _estaEnCarpetaGenerada(String ruta) {
  final rutaRelativa = _rutaRelativaAlProyecto(ruta);
  if (rutaRelativa == null) return false;
  final primeraCarpeta = rutaRelativa.split('/').first.toLowerCase();
  return carpetasGeneradas.contains(primeraCarpeta);
}

/// Devuelve la ruta relativa a la raíz del proyecto, con `/` como separador,
/// o null si el archivo está fuera del proyecto.
String? _rutaRelativaAlProyecto(String ruta) {
  final raiz =
      Platform.environment['CLAUDE_PROJECT_DIR'] ?? Directory.current.path;
  final rutaNormalizada = _normalizar(ruta);
  final raizNormalizada = '${_normalizar(raiz)}/';
  if (!rutaNormalizada.startsWith(raizNormalizada)) return null;
  return rutaNormalizada.substring(raizNormalizada.length);
}

/// Unifica separadores y mayúsculas, porque Windows no las distingue en las
/// rutas.
String _normalizar(String ruta) {
  final conBarras = ruta.replaceAll(r'\', '/');
  final sinBarraFinal = conBarras.endsWith('/')
      ? conBarras.substring(0, conBarras.length - 1)
      : conBarras;
  return Platform.isWindows ? sinBarraFinal.toLowerCase() : sinBarraFinal;
}
