---
name: verificar-entrega
description: Ejecuta la rutina oficial antes de entregar (formateo, análisis estático y tests de Flutter) y corrige lo que falle.
disable-model-invocation: true
---

Ejecutá en orden:
1. `dart format lib test`
2. `flutter analyze`
3. `flutter test`

Si `flutter analyze` reporta errores, warnings o infos, corregilos respetando las skills `mvvm-itu` y `clean-dart-itu`.

Si falla un test, averiguá primero si el que está mal es el código o el test. No cambies lo que espera un test solo para que pase: si el comportamiento esperado no está claro, preguntá.

Después de corregir, volvé a correr los tres comandos. Si después de 3 intentos sigue fallando algo, pará y reportá qué falla, qué probaste y qué falta decidir.

Al final, resumí el resultado: archivos formateados, problemas de analyze y tests que pasan o fallan.
