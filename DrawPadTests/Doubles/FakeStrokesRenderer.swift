import Foundation
@testable import DrawPad

/// Renderizador falso: devuelve una "imagen" fija y recuerda qué le pidieron.
final class FakeStrokesRenderer: StrokesRenderer {
    private(set) var rendered: [(strokes: Data, theme: CanvasTheme)] = []

    func snapshot(of strokesData: Data, theme: CanvasTheme) -> StrokesSnapshot? {
        rendered.append((strokesData, theme))
        return StrokesSnapshot(image: Data("png".utf8), frame: CGRect(x: 10, y: 20, width: 300, height: 200))
    }
}
