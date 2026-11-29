---
name: refactoring-itu
description: Metodología de refactoring seguro de la cátedra del ITU (pasos chicos, pruebas de caracterización, commits atómicos y catálogo de code smells). Usala solo cuando se pide refactorizar, limpiar o reorganizar código sin cambiar su comportamiento, o al auditar code smells.
---

# Refactoring seguro (cátedra ITU)

## 1. Regla de los dos sombreros
- Refactorizar es cambiar la estructura interna sin cambiar el comportamiento observable. Mientras se refactoriza no se agregan funcionalidades ni se cambian resultados de negocio.
- Si aparece un bug real: escribir un test que lo demuestre y corregirlo en un commit aparte.
- No reescribir desde cero: transformar el código existente en pasos chicos, con la app compilando en cada paso.

## 2. Red de seguridad antes de tocar código
- Si el ViewModel, repositorio o flujo no tiene tests suficientes, escribir primero pruebas de caracterización: verifican lo que hoy devuelve, el estado que emite y lo que le pide al repositorio o servicio, sin depender de detalles internos que van a cambiar.
- Correr `flutter test` antes de empezar y después de cada paso. No dejar tests en rojo.

## 3. Pasos
- Mover y mejorar por separado: primero mover o extraer a la capa correcta sin cambiar la lógica, correr `flutter test` y cerrar el paso. Limpiar nombres, encapsular y extraer métodos va en un paso posterior.
- Orden sugerido:
    1. Renombrar identificadores misteriosos (`cvm`, `l`, `e`, `f`) y convertir métodos simples en getters.
    2. Encapsular campos privados (`_`) y exponer getters de solo lectura (`List.unmodifiable`).
    3. Reemplazar booleanos posicionales por parámetros con nombre y números mágicos por constantes.
    4. Extraer métodos o getters para eliminar duplicación y usar cláusulas de guarda.
    5. Reemplazar primitivos de estado (`int`, `String`) por `enum`.
    6. Mover la lógica fuera de lugar a su capa y eliminar comentarios desodorante y código muerto.
- Commits atómicos: al terminar cada paso en verde, proponer el commit con un mensaje descriptivo (por ejemplo, `Extraer contrato TurnoRepository`). Hacerlo solo si la persona lo pidió o lo aprobó.
- Si un paso rompe tests y no se resuelve rápido, revertir solo los archivos de ese paso (`git restore <archivos>`) y dividirlo en pasos más chicos. Nunca `git restore .` ni `git checkout .`: borran también cambios que no son del paso. Ante la duda, preguntar.

## 4. Code smells a nombrar en las auditorías
*Nombre misterioso*, *Datos expuestos*, *Argumento bandera*, *Número mágico*, *Código duplicado*, *Obsesión por los primitivos*, *Condicionales anidados*, *Lógica fuera de lugar*, *Comentarios desodorante* y *Código muerto*.
