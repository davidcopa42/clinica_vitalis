---
name: auditar-mvvm
description: Audita el proyecto contra MVVM, código limpio y code smells del ITU, y arma un plan de pasos chicos sin modificar archivos.
disable-model-invocation: true
---

Delegá la revisión en el subagente `revisor-itu`, que es de solo lectura. Si el proyecto es grande, podés lanzar uno por funcionalidad de `lib/ui/`. Con sus hallazgos, armá un diagnóstico de `lib/` y `test/` con estas secciones:

1. **Arquitectura MVVM**: violaciones por módulo, según la skill `mvvm-itu`. Por ejemplo: vistas que llaman servicios o crean su propio ViewModel, `BuildContext` en ViewModels, repositorios sin contrato `abstract class`, dependencias opcionales o creadas adentro.
2. **Code smells**: los olores presentes, con su nombre del catálogo de `refactoring-itu` y su ubicación `archivo:línea`.
3. **Red de seguridad (`test/`)**: qué módulos o ViewModels no tienen tests y necesitan pruebas de caracterización antes de tocarse.
4. **Plan de pasos chicos**: una tabla ordenada de lo más seguro a lo más delicado. Separá "mover de capa" de "limpiar código" e indicá, para cada paso, qué test se corre y qué commit se propone.

No modifiques ningún archivo. Esperá mi confirmación.
