# 0028. Estantes de madera en la galería

- **Estado:** Aceptada
- **Fecha:** 2026-12-06

## Contexto

La galería era una cuadrícula sobre fondo negro: con muchos cuadernos se
pierde uno y se ve triste. Se eligió (con un mock de tres opciones) la
**C**: los cuadernos se ordenan en **estantes** con nombre, cada estante es
una repisa de madera con una fila de tapas (las que quepan) y «Ver todos»
abre el estante completo. Debe verse igual en el iPad, el iPhone y DrawPad
para Windows, y los cuadernos se pasan entre ellos con archivos `.drawpad`.

## Decisión

1. **Un estante es un nombre en el cuaderno** (`Notebook.shelf`, opcional).
   No hay una lista de estantes aparte: un estante existe mientras tenga
   algún cuaderno. Así viaja solo en cada `.drawpad` y no hay que
   sincronizar nada más.
2. La galería se arma en el dominio (`Bookcase.shelves`):
   - **Recientes** primero, con todos los cuadernos del más reciente al más
     antiguo.
   - Después los estantes del usuario, por orden alfabético.
   - Al final **Sin estante**, solo si hay cuadernos sueltos y algún
     estante (si no, sería igual que Recientes).
3. Casos de uso: `MoveToShelfUseCase` (poner, crear al poner el primero, o
   sacar) y `RenameShelfUseCase` (cambia el nombre en todos sus cuadernos;
   si el nombre ya existe, los estantes se juntan).
4. El `.drawpad` lleva `shelf` en el cuaderno. **No cambia la versión del
   formato** (sigue la 2): es opcional y las apps de antes lo ignoran. En
   SwiftData es la columna opcional `NotebookRecord.shelf` (ver 0007).
5. La madera se dibuja con degradados y líneas, sin imágenes. En el iPhone
   caben tres tapas por fila; en el iPad, las que quepan de 150 puntos.
   Las hojas y la fecha pasan al menú de la tapa (y a VoiceOver).

## Alternativas consideradas

- **A · solo el fondo de madera:** más simple, pero no ordena nada.
- **B · estantes sobre fondo oscuro:** ordena, pero seguía sin calidez.
- **Una lista de estantes guardada aparte:** permitiría estantes vacíos,
  pero habría que pasarla también entre dispositivos y resolver conflictos.

## Consecuencias

- Un estante vacío desaparece; para crear uno se mueve a él un cuaderno.
- Un cuaderno está en un solo estante (además de Recientes).
- Importar un `.drawpad` lo deja en el estante con el que se exportó.
