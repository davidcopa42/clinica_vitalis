---
name: clean-dart-itu
description: Código limpio en Dart y Flutter según Effective Dart y la cátedra del ITU. Usala al escribir o revisar código Dart, para elegir nombres de clases, variables y métodos, partir funciones o widgets largos y escribir doc comments.
---

# Código limpio en Dart y Flutter (cátedra ITU)

El formato, el orden de imports, las comillas simples y `const` ya los controlan `dart format` y `flutter analyze` (ver `analysis_options.yaml`). Esta skill cubre lo que el linter no ve.

## 1. Nombres (Effective Dart)
- Idioma: español para el dominio y la lógica (`cargarTurnos`, `estaCargando`, `TurnoRepository`); inglés solo para las APIs de Flutter (`build`, `notifyListeners`). Sin tildes ni `ñ` en los identificadores.
- Formato:
    - `UpperCamelCase`: clases, enums, extensiones y typedefs. Las siglas de más de 2 letras se escriben como palabra (`HttpService`).
    - `lowerCamelCase`: variables, parámetros, métodos, valores de enum y constantes (`descuentoMaximo = 0.3`, no `DESCUENTO_MAXIMO` ni `kDescuento`).
    - `lowercase_with_underscores`: archivos y carpetas (`turno_view_model.dart`).
- Significado:
    - Variables: sustantivos claros (no `x`, `aux`, `tmp`, `data`, `l`, `e`).
    - Booleanos: pregunta positiva de sí o no (`estaCargando`, `tieneTurnos`, `puedeConfirmar`).
    - Métodos de acción: verbo en infinitivo. Preferir los verbos del README (`obtener`, `listar`, `buscar`, `solicitar`, `confirmar`, `cancelar`, `registrar`, `actualizar`, `validar`). No es una lista cerrada: el código también usa `cargar`, `guardar` y `refrescar`.
    - Getters: sustantivos sin prefijo `get` (`totalTexto`, no `getTotalTexto()`), rápidos y sin efectos secundarios.

## 2. Funciones
- Una función hace una sola cosa. Si hace varias, se divide en getters o funciones privadas.
- Cláusulas de guarda (`if (!puedeConfirmar) return;`) en vez de `if` anidados.
- Nada de booleanos posicionales: usar parámetros con nombre (`obtenerTurnos(forzarRecarga: true)`). Con más de 4 parámetros, agruparlos en un modelo.
- Los valores literales con significado van a constantes con nombre (`const centavosPorPeso = 100;`).
- Una regla de formato o de cálculo vive en un solo lugar (función o getter compartido).

## 3. Widgets
- Partes de un `build()` largo se extraen a clases `StatelessWidget` en su propio archivo, no a métodos privados que devuelven `Widget` (`Widget _buildItem()`).
- Un widget hijo recibe solo los datos que muestra (`String`, modelos) y callbacks (`VoidCallback? onConfirmar`), no el ViewModel entero si no lo necesita.
- `build()` no calcula ni formatea: los textos llegan listos desde el ViewModel o desde `lib/ui/core/formato.dart`.

## 4. Archivos y documentación
- Un archivo por clase pública, con el mismo nombre que la clase. Las clases auxiliares del mismo archivo son privadas (`_`). Hay dos excepciones aceptadas:
    - Una excepción va en el mismo archivo que el contrato que la lanza (`TurnoNoDisponibleException` en `turno_repository.dart`, `AuthException` en `auth_repository.dart`).
    - Los fakes compartidos de `test/fakes/` pueden agruparse en un archivo (`dependencias_falsas.dart`).
- Doc comments `///` en las clases y métodos públicos de `data/` y `view_models/`: empiezan con una oración resumen terminada en punto y citan otras clases entre corchetes (`[TurnoService]`).
- No dejar código viejo comentado.
