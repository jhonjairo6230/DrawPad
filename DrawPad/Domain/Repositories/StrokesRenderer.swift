import Foundation

/// Puerto: dibuja los trazos de una hoja como imagen. Lo implementa
/// Presentation con PencilKit; así el dominio no depende de PencilKit.
protocol StrokesRenderer {
    /// `nil` si la hoja no tiene trazos o no se pudo dibujar.
    func snapshot(of strokesData: Data, theme: CanvasTheme) -> StrokesSnapshot?
}
