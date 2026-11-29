// Hook Stop: cuando Claude termina de responder, corre `flutter analyze` y
// `flutter test` si cambió algo en lib/ o test/ desde la última verificación
// que pasó.
//
// Si algo falla, termina con código 2 y escribe el error en stderr: Claude
// Code se lo muestra a Claude para que lo corrija antes de terminar.
import 'dart:convert';
import 'dart:io';

/// Código de salida que le indica a Claude Code que siga trabajando.
const codigoBloquear = 2;

/// Cantidad máxima de líneas de error que se le devuelven a Claude.
const maximoLineasDeError = 60;

/// Archivo donde se guarda el estado de la última verificación que pasó.
/// `.dart_tool/` ya está en el .gitignore.
const rutaEstado = '.dart_tool/claude_ultima_verificacion.txt';

Future<void> main() async {
  // Claude Code indica la raíz del proyecto en esta variable de entorno.
  final raizProyecto = Platform.environment['CLAUDE_PROJECT_DIR'];
  if (raizProyecto != null) Directory.current = raizProyecto;

  if (await _yaSeReintento()) return;

  final estadoActual = await _calcularEstadoDeCambios();
  if (estadoActual.isEmpty) return;

  final archivoEstado = File(rutaEstado);
  if (archivoEstado.existsSync() &&
      archivoEstado.readAsStringSync() == estadoActual) {
    return;
  }

  // --no-pub evita que `pub get` llene la salida de ruido.
  final analisis = await _correr('flutter', ['analyze', '--no-pub']);
  if (analisis.exitCode != 0) {
    _bloquear('flutter analyze encontró problemas', analisis);
    return;
  }

  final tests = await _correr('flutter', [
    'test',
    '--no-pub',
    '--reporter=failures-only',
  ]);
  if (tests.exitCode != 0) {
    _bloquear('flutter test tiene tests fallando', tests);
    return;
  }

  archivoEstado.writeAsStringSync(estadoActual);
}

/// Evita un bucle: si Claude ya está reintentando por este mismo hook, no se
/// vuelve a bloquear.
Future<bool> _yaSeReintento() async {
  try {
    final entrada = await stdin.transform(utf8.decoder).join();
    final datos = jsonDecode(entrada) as Map<String, dynamic>;
    return datos['stop_hook_active'] == true;
  } on FormatException {
    return false;
  }
}

/// Describe los cambios sin commitear de lib/ y test/: la salida de
/// `git status` más la fecha y el tamaño de cada archivo cambiado. Si no hay
/// cambios, devuelve un texto vacío.
Future<String> _calcularEstadoDeCambios() async {
  final estado = await _correr('git', [
    'status',
    '--porcelain',
    '--untracked-files=all',
    '--',
    'lib',
    'test',
  ]);
  final lineas = (estado.stdout as String)
      .split('\n')
      .where((linea) => linea.trim().isNotEmpty);

  final descripcion = StringBuffer();
  for (final linea in lineas) {
    // En un archivo renombrado, git muestra "viejo -> nuevo".
    final ruta = linea.substring(3).split(' -> ').last.trim();
    final archivo = File(ruta);
    descripcion.write(linea);
    if (archivo.existsSync()) {
      final datos = archivo.statSync();
      descripcion.write(' ${datos.modified.millisecondsSinceEpoch}');
      descripcion.write(' ${datos.size}');
    }
    descripcion.writeln();
  }
  return descripcion.toString();
}

Future<ProcessResult> _correr(String comando, List<String> argumentos) {
  // runInShell hace falta en Windows, donde `flutter` es un archivo .bat.
  return Process.run(comando, argumentos, runInShell: true);
}

void _bloquear(String motivo, ProcessResult resultado) {
  final salida = '${resultado.stdout}\n${resultado.stderr}'
      .split('\n')
      .where((linea) => linea.trim().isNotEmpty)
      .toList();
  final ultimasLineas = salida.length > maximoLineasDeError
      ? salida.sublist(salida.length - maximoLineasDeError)
      : salida;

  stderr.writeln('$motivo. Corregilo antes de terminar:');
  stderr.writeln(ultimasLineas.join('\n'));
  exitCode = codigoBloquear;
}
