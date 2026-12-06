import XCTest
@testable import DrawPad

/// El renderizador real (PencilKit) con hojas sin trazos. Que una hoja con
/// trazos da imagen se comprueba en el iPad al exportar.
final class PencilKitStrokesRendererTests: XCTestCase {
    func testAPageWithoutStrokesHasNoImage() {
        XCTAssertNil(PencilKitStrokesRenderer().snapshot(of: Data(), theme: .light))
    }

    func testDataThatIsNotADrawingHasNoImage() {
        XCTAssertNil(PencilKitStrokesRenderer().snapshot(of: Data("no son trazos".utf8), theme: .dark))
    }
}
