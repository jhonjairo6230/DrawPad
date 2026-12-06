# 0027. El `.drawpad` lleva una imagen de los trazos de cada hoja

- **Estado:** Aceptada
- **Fecha:** 2026-12-06

## Contexto

DrawPad para Windows importa los mismos `.drawpad`, pero los trazos del Pencil
están en el formato de PencilKit (`PKDrawing`), que solo existe en Apple.
Se decidió que en Windows los dibujos del iPad **se vean pero no se editen**
(lo que se dibuje en Windows llegará al iPad como imagen).

## Decisión

1. Al exportar, cada hoja de dibujo con trazos lleva `strokesImage`: un PNG
   con fondo transparente de sus trazos y el rectángulo que ocupan en la hoja
   (`x`, `y`, `width`, `height`, en las mismas coordenadas que los elementos).
   La tinta se pinta con el aspecto del papel (claro u oscuro).
2. **No cambia la versión del formato** (sigue la 2): el campo es opcional y
   Swift ignora los que no conoce, así que un iPad o iPhone sin actualizar
   sigue abriendo estos archivos.
3. Al importar, el iPad **no lo lee**: rehace la imagen desde los trazos.
4. El dominio no conoce PencilKit: pide la imagen al puerto `StrokesRenderer`,
   que implementa `PencilKitStrokesRenderer` (en `PencilKitCanvas.swift`) y se
   conecta en `AppContainer`. Sin él, el archivo sale sin imágenes.

## Alternativas consideradas

- **Un formato común de trazos (puntos) editable en los dos lados:** más
  potente, pero cambia mucho el iPad y no se pidió.
- **Subir a la versión 3:** las apps sin actualizar rechazarían archivos que
  sí pueden leer.
- **Usar la miniatura que ya existe:** es pequeña y lleva el papel; no sirve
  para mostrar la hoja a tamaño real.

## Consecuencias

- Windows puede mostrar lo dibujado con el Pencil, encima del papel y junto a
  los elementos.
- Los archivos pesan más (una imagen a doble resolución por hoja con trazos).
- Si en Windows se cambia una hoja del iPad, la imagen que trae no se toca:
  el iPad sigue siendo dueño de sus trazos.
