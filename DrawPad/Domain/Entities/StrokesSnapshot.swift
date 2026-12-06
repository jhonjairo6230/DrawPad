import Foundation

/// Los trazos de una hoja ya dibujados como imagen, con el sitio que ocupan en
/// la hoja (las mismas coordenadas que los elementos).
///
/// Va en el archivo `.drawpad` para que otra app que no conoce PencilKit
/// (DrawPad para Windows) pueda **ver** los dibujos del Pencil (ver
/// docs/adr/0027). El iPad no lo lee: rehace la imagen desde los trazos.
struct StrokesSnapshot: Equatable {
    /// PNG con fondo transparente.
    let image: Data
    /// Dónde va la imagen en la hoja.
    let frame: CGRect
}
