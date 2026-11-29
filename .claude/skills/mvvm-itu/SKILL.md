---
name: mvvm-itu
description: Arquitectura en capas y MVVM de la cátedra del ITU (ChangeNotifier + ListenableBuilder). Usala al crear, mover o revisar pantallas, ViewModels, repositorios, servicios o modelos, y al decidir en qué capa va una lógica o quién crea una dependencia.
---

# Arquitectura en capas y MVVM (cátedra ITU)

## 1. Dirección de las dependencias
`View -> ViewModel -> Repository -> Service`, siempre hacia abajo. La UI conoce a los datos; los datos no conocen a la UI. Ninguna capa se saltea un escalón.

## 2. Capas (`lib/`)
- `lib/main.dart`: arma de abajo hacia arriba Services → Repositories → `Dependencias` (`lib/dependencias.dart`, que agrupa los contratos) → `SesionViewModel`. Los ViewModels de pantalla los crea `PuertaSesion` según el `EstadoSesion`, o quien navega, justo antes de `Navigator.push`. La pantalla recibe el ViewModel ya creado y lo descarta al cerrarse.
- `lib/domain/models/`: clases Dart puras con `fromMap`/`toMap`/`copyWith`. No importan `package:flutter/...`.
- `lib/data/services/`: hablan con el exterior (Firebase, SQLite, `shared_preferences`, notificaciones, conectividad). Devuelven datos crudos (`Map<String, dynamic>`, listas) con `Future` o `Stream`. No guardan estado entre llamadas ni aplican reglas de negocio.
- `lib/data/repositories/`: fuente de verdad de cada entidad. Un contrato `abstract class <Entidad>Repository` (`<entidad>_repository.dart`) y una implementación `<Entidad>Repositorio<Local|Firebase|Firestore|Simulado>` (`<entidad>_repositorio_<tipo>.dart`), que recibe su Service como parámetro `required`. Convierten datos crudos en modelos y traducen los errores del Service en excepciones del dominio (por ejemplo, `TurnoNoDisponibleException`). Un repositorio no conoce a otros repositorios.
- `lib/ui/<funcionalidad>/view_models/`: `<Funcionalidad>ViewModel extends ChangeNotifier`. Reciben contratos de repositorio (no clases concretas) como parámetros `required`. Guardan el estado de la pantalla (enum `EstadoCarga`, listas privadas expuestas con `List.unmodifiable`) y exponen comandos y textos ya formateados. Solo importan `package:flutter/foundation.dart`: nada de `material.dart` ni `BuildContext`.
- `lib/ui/<funcionalidad>/widgets/`: pantallas `<Funcionalidad>Screen` y sub-widgets. Escuchan al ViewModel con `ListenableBuilder`, dibujan el estado y llaman comandos. No llaman servicios, no convierten datos y no crean su propio ViewModel en `initState` ni en `build`.
- `lib/ui/core/`: widgets, formatos y enums compartidos entre pantallas (`EstadoCarga`, `MensajeError`, `formato.dart`).

## 3. Errores a detectar o corregir
- Datos en la UI: llamar a un Service o usar `Future.delayed` dentro de un widget.
- ViewModel acoplado a Flutter: usar `BuildContext` en el ViewModel (por ejemplo, para `Navigator` o `SnackBar`). El ViewModel expone un estado (de error, de navegación pendiente) y la `Screen` reacciona.
- Acoplamiento fuerte: depender de la implementación concreta del repositorio en vez del contrato, o crear las propias dependencias en vez de recibirlas por constructor.
- Estado mutable expuesto: devolver `_lista` en un getter en vez de `List.unmodifiable(_lista)`.
