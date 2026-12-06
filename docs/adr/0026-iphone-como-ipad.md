# 0026. El iPhone puede lo mismo que el iPad, con el dedo

- **Estado:** Aceptada
- **Fecha:** 2026-12-05
- **Cambia:** [ADR 0018](0018-iphone-solo-lectura.md),
  [ADR 0022](0022-diagramas-en-iphone.md) y el punto 2 de
  [ADR 0024](0024-cuadernos-en-iphone.md): en el iPhone ya no hay áreas
  escondidas.

## Contexto

El iPhone empezó en solo lectura ([ADR 0018](0018-iphone-solo-lectura.md)) y
fue ganando Markdown, diagramas y cuadernos (ADR 0021, 0022 y 0024), pero sin
trazos: se pensó que, sin Apple Pencil y con poca pantalla, dibujar con el
dedo chocaba con desplazar la hoja y que la paleta no cabía.

Las apps de Apple (Freeform, Notas) muestran que funciona: PencilKit acepta
el dedo en el iPhone, la paleta compacta va abajo, y **un dedo dibuja y dos
desplazan y amplían**. Es lo mismo que ya hace el iPad con "Dibujar con el
dedo" encendido.

## Decisión

1. **Mismos permisos en iPad e iPhone** (`EditingCapabilities.full`): trazos,
   deshacer, papel, suavizar, borrar todo, cuadros de texto, pegar, figuras,
   Mermaid, Markdown, portada dibujada y borrar hojas de cualquier tipo. Se
   quita `EditingCapabilities.phone`; los permisos siguen existiendo por si
   hace falta esconder un área entera más adelante.
2. **Lo que cambia por dispositivo es la adaptación, no lo que se puede
   hacer**: `DeviceProfile` (`.tablet` / `.phone`, decidido en
   `AppContainer`; `-phoneMode` en las pruebas):
   - en el iPhone, **"Dibujar con el dedo" empieza encendido**;
   - la hoja empieza **ajustada al ancho** (`PencilKitCanvas(fitsWidth:)`);
   - la barra del lienzo es **compacta**: *Insertar* y *Más*; dentro de *Más*
     van *Deshacer*, *Rehacer*, *Fondo*, las opciones de dibujo y
     *Compartir*. La paleta de PencilKit del iPhone también trae deshacer y
     rehacer.
3. El lienzo separa dos ideas que antes iban juntas en `isReadOnly`:
   `allowsDrawing` (hay trazos y paleta) y `fitsWidth` (la hoja se ajusta al
   ancho).
4. Los trazos son los mismos (`PKDrawing`): lo dibujado con el dedo en el
   iPhone se sigue con el Pencil en el iPad, y al revés.

## Alternativas consideradas

- **Un botón "Modo dibujo" que alterne un dedo para desplazar y un dedo para
  dibujar:** más pasos para lo más frecuente; "Dibujar con el dedo" ya cumple
  ese papel y se puede apagar desde *Más*.
- **Una barra inferior en el iPhone:** choca con la paleta de PencilKit, que
  en el iPhone se coloca abajo.

## Consecuencias

- En el iPhone, desplazar la hoja es con dos dedos mientras "Dibujar con el
  dedo" está encendido (como en el iPad con el dedo).
- El gesto de volver de iOS 26 (deslizar a la derecha) ya no saca del
  cuaderno sin querer: el lienzo se queda con el arrastre para dibujar.
- La pantalla de dibujar la portada usa su propia barra, que en el iPhone va
  justa de espacio; se revisará en el dispositivo.
