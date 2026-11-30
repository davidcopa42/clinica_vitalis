# Publicación en Android

Pasos para generar una versión de release firmada de Clínica Vitalis y dejar evidencia de las pruebas en un teléfono real.

## 1. Crear la clave de firma (una sola vez)

Google Play exige que cada versión se firme siempre con la **misma** clave. Si se pierde la clave o su contraseña, no se puede volver a publicar una actualización de la app. Guardala fuera del repositorio y con una copia de respaldo.

```bash
keytool -genkey -v -keystore C:/Users/TU_USUARIO/claves/clinica_vitalis_release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias clinica_vitalis
```

`keytool` viene con el JDK 17. El comando pide dos contraseñas, la del almacén y la de la clave, y los datos de quien firma.

## 2. Configurar `android/key.properties`

1. Copiá `android/key.properties.example` como `android/key.properties`.
2. Completá las dos contraseñas y la ruta al `.jks`.

`android/key.properties`, `*.jks` y `*.keystore` están en `android/.gitignore`: **nunca** se suben al repositorio.

Si no existe `android/key.properties`, el build de release usa la clave de debug (ver `android/app/build.gradle.kts`). Sirve para probar, pero Google Play rechaza esa versión.

## 3. Generar la versión de release

```bash
flutter build appbundle --release   # para subir a Google Play (.aab)
flutter build apk --release         # para instalar a mano en un teléfono (.apk)
```

Los archivos quedan en:
- `build/app/outputs/bundle/release/app-release.aab`
- `build/app/outputs/flutter-apk/app-release.apk`

Para confirmar con qué clave se firmó el APK, usá `apksigner`, que viene con el SDK de Android. `keytool -printcert` no sirve para esto, porque no entiende el formato de firma que usa Android ahora. En PowerShell:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\apksigner.bat" verify --print-certs build\app\outputs\flutter-apk\app-release.apk
```

Cambiá `36.0.0` por la versión que tengas en `build-tools`. El `certificate DN` tiene que ser el que pusiste al crear la clave, no `CN=Android Debug`.

## 4. Versión

La versión sale de `pubspec.yaml` (`version: 1.0.0+1`):
- `1.0.0` es la versión que ve el usuario.
- `+1` es el número interno, que tiene que **subir** en cada versión que se publique.

## 5. Identificador de la app (`applicationId`)

Es `ar.edu.itu.clinicavitalis`, en Android (`applicationId` y `namespace` en `android/app/build.gradle.kts`) y en iOS (bundle ID en `ios/Runner.xcodeproj/project.pbxproj`). No es el nombre visible: ese es "Clínica Vitalis" (`android:label` y `CFBundleDisplayName`).

**No se puede cambiar una vez publicada la app**: para Google Play, otro identificador es otra app. Antes se usaba el de la plantilla de Flutter (`com.example...`), que Google Play no acepta.

Si alguna vez hay que cambiarlo, el orden importa. Primero va Firebase, porque `google-services.json` solo funciona con identificadores registrados; si no, el build falla con *"No matching client found for package name"*:

1. En la consola de Firebase, agregar una app Android y una iOS con el identificador nuevo.
2. Correr `flutterfire configure` para regenerar `android/app/google-services.json` y `lib/firebase_options.dart`.
3. Recién después, cambiar el identificador en Gradle y en Xcode, y mover `MainActivity.kt` al paquete nuevo.

### Huellas SHA-1 para el inicio de sesión con Google

Firebase solo deja iniciar sesión con Google desde una app firmada con una clave cuya huella esté cargada. Cada integrante del equipo tiene su propia clave de debug, así que **cada uno tiene que cargar la suya**. Si falta, el login con Google falla con `ApiException: 10`.

1. Obtener la huella (desde `android/`):
   ```bash
   ./gradlew :app:signingReport
   ```
   Copiar el `SHA1` y el `SHA-256` de la variante `debug`. Para publicar, cargar también los de la clave de release (`keytool -list -v -keystore <ruta.jks> -alias clinica_vitalis`).
2. En la consola de Firebase: Configuración del proyecto → app Android `ar.edu.itu.clinicavitalis` → **Agregar huella digital**.
3. Volver a descargar `google-services.json` (o correr `flutterfire configure`) y commitearlo.

## 6. Pruebas en un teléfono real

Instalá el APK de release (`flutter install --release`, o copiándolo al teléfono) y completá esta tabla para el informe:

| Dato | Valor |
|---|---|
| Teléfono (marca y modelo) | |
| Versión de Android | |
| Versión de la app (`pubspec.yaml`) | |
| Fecha de la prueba | |

| Flujo | Resultado | Captura |
|---|---|---|
| Crear cuenta, verificar correo y completar perfil | | |
| Iniciar sesión con Google | | |
| Pedir un turno y confirmarlo | | |
| Aceptar el permiso de notificaciones y recibir el recordatorio | | |
| Rechazar el permiso de notificaciones (la app sigue funcionando) | | |
| Tocar el recordatorio con la app cerrada (abre Mis turnos) | | |
| Cancelar un turno | | |
| Registrar síntomas, salir de la app y volver (se recupera el borrador) | | |
| Modo avión (aparece el aviso de sin conexión) | | |
| Al día siguiente, los turnos vencidos se borraron (WorkManager) | | |
