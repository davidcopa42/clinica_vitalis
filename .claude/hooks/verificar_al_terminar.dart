// Hook Stop: cuando Claude termina de responder, corre `flutter analyze` y
// `flutter test` si cambió algo desde la última verificación que pasó.
//
// "Algo cambió" significa: hay cambios sin commitear en lib/, test/ o en los
// archivos de configuración de Dart, o se hizo un commit nuevo.
//
// Si algo falla, termina con código 2 y escribe el error en stderr: Claude
// Code se lo muestra a Claude para que lo corrija antes de terminar. Para no
// entrar en un bucle, bloquea como máximo [maximoBloqueosSeguidos] veces
// seguidas; después deja terminar y la verificación vuelve a correr en el
// turno siguiente, porque el estado que pasó no se guardó.
import 'dart:convert';
import 'dart:io';

/// Código de salida que le indica a Claude Code que siga trabajando.
const codigoDeSalidaBloqueante = 2;

/// Cantidad máxima de líneas de error que se le devuelven a Claude.
const maximoLineasDeError = 60;

/// Cuántas veces seguidas se puede bloquear antes de dejar terminar.
const maximoBloqueosSeguidos = 2;

/// Rutas cuyos cambios disparan la verificación.
const rutasVigiladas = [
  'lib',
  'test',
  'pubspec.yaml',
  'pubspec.lock',
  'analysis_options.yaml',
];

/// En `git status --porcelain`, la ruta empieza después de los dos
/// caracteres del código de estado y un espacio (por ejemplo, ` M lib/a.dart`).
const anchoCodigoDeEstado = 3;

/// Estado de la última verificación que pasó. `.dart_tool/` está en el
/// .gitignore.
final archivoUltimaVerificacion = File(
  '.dart_tool/claude_ultima_verificacion.txt',
);

/// Cantidad de bloqueos seguidos en el turno actual.
final archivoBloqueosSeguidos = File('.dart_tool/claude_bloqueos_seguidos.txt');

Future<void> main() async {
  // Claude Code indica la raíz del proyecto en esta variable de entorno.
  final raizProyecto = Platform.environment['CLAUDE_PROJECT_DIR'];
  if (raizProyecto != null) Directory.current = raizProyecto;

  final estaReintentando = await _leerEstaReintentando();
  if (!estaReintentando) _guardarBloqueosSeguidos(0);
  if (estaReintentando && _leerBloqueosSeguidos() >= maximoBloqueosSeguidos) {
    _guardarBloqueosSeguidos(0);
    return;
  }

  final estadoActual = await _calcularEstadoActual();
  final hayVerificacionPrevia = archivoUltimaVerificacion.existsSync();
  if (hayVerificacionPrevia &&
      archivoUltimaVerificacion.readAsStringSync() == estadoActual) {
    return;
  }
  // La primera vez, si no hay cambios sin commitear, se toma el estado actual
  // como punto de partida sin verificar, para no tardar después de una simple
  // pregunta.
  if (!hayVerificacionPrevia && !_hayCambiosSinCommitear(estadoActual)) {
    _guardarUltimaVerificacion(estadoActual);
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

  _guardarUltimaVerificacion(estadoActual);
  _guardarBloqueosSeguidos(0);
}

/// Indica si Claude ya está reintentando terminar después de un bloqueo de
/// este hook. Si la entrada no se puede leer, supone que no.
Future<bool> _leerEstaReintentando() async {
  try {
    final entrada = await stdin.transform(utf8.decoder).join();
    // Con un patrón, un JSON que no es un objeto no lanza error: no coincide.
    if (jsonDecode(entrada) case {'stop_hook_active': true}) return true;
    return false;
  } on FormatException {
    return false;
  }
}

/// Describe el estado del proyecto: el commit actual y una huella de cada
/// archivo vigilado con cambios sin commitear.
Future<String> _calcularEstadoActual() async {
  final commitActual = await _correr('git', ['rev-parse', 'HEAD']);
  final resultadoGit = await _correr('git', [
    'status',
    '--porcelain',
    '-z',
    '--untracked-files=all',
    '--',
    ...rutasVigiladas,
  ]);

  if (commitActual.exitCode != 0 || resultadoGit.exitCode != 0) {
    // Sin git no se puede saber qué cambió: se fuerza la verificación con un
    // estado que nunca coincide con el guardado.
    stderr.writeln('Aviso: git falló; se verifica igual.');
    return 'git-fallo ${DateTime.now().microsecondsSinceEpoch}';
  }

  final descripcion = StringBuffer()
    ..writeln('commit ${(commitActual.stdout as String).trim()}');
  for (final entrada in _leerEntradasDeGit(resultadoGit.stdout as String)) {
    descripcion
        .writeln('$entrada ${_huellaDeArchivo(_rutaDeEntrada(entrada))}');
  }
  return descripcion.toString();
}

/// Separa la salida de `git status --porcelain -z` en entradas.
///
/// Con `-z`, las rutas vienen sin comillas ni escapes y separadas por un
/// carácter nulo. En un renombre (`R`) o una copia (`C`), git agrega a
/// continuación la ruta original, que se descarta.
List<String> _leerEntradasDeGit(String salida) {
  final campos = salida.split('\x00').where((campo) => campo.isNotEmpty);
  final entradas = <String>[];
  var saltearSiguiente = false;
  for (final campo in campos) {
    if (saltearSiguiente) {
      saltearSiguiente = false;
      continue;
    }
    entradas.add(campo);
    final codigoDeEstado = campo.substring(0, anchoCodigoDeEstado - 1);
    saltearSiguiente =
        codigoDeEstado.contains('R') || codigoDeEstado.contains('C');
  }
  return entradas;
}

String _rutaDeEntrada(String entrada) => entrada.substring(anchoCodigoDeEstado);

/// Fecha de modificación y tamaño del archivo, o `borrado` si ya no existe.
String _huellaDeArchivo(String ruta) {
  final archivo = File(ruta);
  if (!archivo.existsSync()) return 'borrado';
  final metadatos = archivo.statSync();
  return '${metadatos.modified.microsecondsSinceEpoch} ${metadatos.size}';
}

/// Indica si el estado incluye algún archivo con cambios, además del commit.
bool _hayCambiosSinCommitear(String estado) =>
    estado.trim().split('\n').length > 1;

int _leerBloqueosSeguidos() {
  if (!archivoBloqueosSeguidos.existsSync()) return 0;
  return int.tryParse(archivoBloqueosSeguidos.readAsStringSync()) ?? 0;
}

void _guardarBloqueosSeguidos(int cantidad) =>
    _escribirArchivo(archivoBloqueosSeguidos, '$cantidad');

void _guardarUltimaVerificacion(String estado) =>
    _escribirArchivo(archivoUltimaVerificacion, estado);

/// Escribe el archivo y crea su carpeta si todavía no existe (por ejemplo,
/// `.dart_tool/` en un clon nuevo, antes de `flutter pub get`).
void _escribirArchivo(File archivo, String contenido) {
  archivo.parent.createSync(recursive: true);
  archivo.writeAsStringSync(contenido);
}

/// Decodifica la salida como UTF-8. Sin esto, en Windows se usa la
/// codificación vieja del sistema y una `ñ` en una ruta se lee mal.
const utf8Tolerante = Utf8Codec(allowMalformed: true);

Future<ProcessResult> _correr(String comando, List<String> argumentos) {
  // runInShell hace falta en Windows, donde `flutter` es un archivo .bat.
  return Process.run(
    comando,
    argumentos,
    runInShell: true,
    stdoutEncoding: utf8Tolerante,
    stderrEncoding: utf8Tolerante,
  );
}

void _bloquear(String motivo, ProcessResult resultado) {
  _guardarBloqueosSeguidos(_leerBloqueosSeguidos() + 1);

  final salida = '${resultado.stdout}\n${resultado.stderr}'
      .split('\n')
      .where((linea) => linea.trim().isNotEmpty)
      .toList();
  final ultimasLineas = salida.length > maximoLineasDeError
      ? salida.sublist(salida.length - maximoLineasDeError)
      : salida;

  stderr.writeln('$motivo. Corregilo antes de terminar:');
  stderr.writeln(ultimasLineas.join('\n'));
  exitCode = codigoDeSalidaBloqueante;
}
