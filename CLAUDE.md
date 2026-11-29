# CLAUDE.md

Clínica Vitalis: app Flutter (Dart >=3.3) para que los pacientes gestionen turnos, síntomas, historia clínica y perfil. Backend: Firebase (Auth + Firestore) más SQLite local. El README describe los módulos y las convenciones del equipo.

## Comandos

```bash
flutter pub get
flutter run                                          # requiere emulador o dispositivo
dart format lib test
flutter analyze
flutter test
flutter test test/auth/sesion_view_model_test.dart   # un archivo
flutter test --plain-name "nombre del test"          # un test por nombre
```

Antes de dar un cambio por terminado, `dart format lib test`, `flutter analyze` y `flutter test` tienen que quedar limpios (`/verificar-entrega`). Los hooks de `.claude/settings.json` formatean cada `.dart` editado y corren analyze y test al terminar si cambió algo en `lib/` o `test/`.

## Arquitectura

MVVM en capas: `View -> ViewModel -> Repository -> Service`. Las reglas de cada capa están en la skill `mvvm-itu`; las de nombres y estilo, en `clean-dart-itu`; las de refactoring, en `refactoring-itu`.

Particularidades de este proyecto:
- `main.dart` arma Services → Repositories → `Dependencias` (`lib/dependencias.dart`, agrupa los contratos) → `SesionViewModel`. Los ViewModels de cada pantalla no se crean ahí: `PuertaSesion` crea y descarta los de cada `EstadoSesion`, y quien navega crea el ViewModel de la pantalla secundaria justo antes de `Navigator.push`. Es el patrón esperado; no hay que moverlo a `main.dart`.
- `EstadoSesion`: `sinSesion` → `correoSinVerificar` → `perfilIncompleto` → `lista`, calculado desde `AuthRepository.cambiosDeSesion` y el perfil en Firestore.
- Comunicación entre módulos: `BusDeEventos` (`lib/data/services/bus_de_eventos.dart`), inyectado por constructor. `TurnoViewModel` publica `TurnoConfirmadoEvento` (subclase de la clase sellada `EventoDeApp`), y `MisTurnosViewModel` e `InicioViewModel` lo escuchan.
- Implementaciones de repositorio: `<entidad>_repositorio_local|firebase|firestore|simulado.dart`, junto a su contrato `<entidad>_repository.dart`.
- WorkManager ejecuta `despacharTareas` (en `main.dart`) en otro isolate: arma sus propios repositorios y no comparte instancias con la app.

## Reglas de dominio que no se ven a simple vista

- Turnos en SQLite (`BaseDatosService`, tabla `turnos`). Cancelar cambia `estado` a `cancelado`, no borra la fila. `TurnoRepository.guardarTurno` lanza `TurnoNoDisponibleException` si el horario está ocupado. Los profesionales iniciales están en `lib/data/services/datos_ejemplo.dart`.
- La historia clínica es simulada (`HistoriaClinicaRepositorioSimulado`: datos de ejemplo, 1 s de demora, flag `simularError`).
- Borradores: `SintomasScreen` y `SolicitarTurnoScreen` guardan en `AppLifecycleListener` mediante `BorradorRepository` (`shared_preferences`, claves `borrador_*`).

## Tests

Fakes escritos a mano que hacen `implements` del contrato del repositorio, sin librería de mocks. Los compartidos están en `test/fakes/`. Ejemplo: `test/auth/sesion_view_model_test.dart`.

## Convenciones

Identificadores en español, sin tildes ni `ñ`; solo los términos de Flutter quedan en inglés (`build`, `notifyListeners`). Pantallas `<Funcionalidad>Screen`. Detalle completo en el README §Convenciones y en `clean-dart-itu`.
