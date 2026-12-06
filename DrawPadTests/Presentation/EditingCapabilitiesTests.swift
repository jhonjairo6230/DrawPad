import XCTest
@testable import DrawPad

final class EditingCapabilitiesTests: XCTestCase {
    /// Todo menos dibujar: sirve para comprobar que cada área se esconde sola.
    private let withoutDrawing = EditingCapabilities(
        canManageNotebooks: true, canDraw: false, canEditDiagrams: true, canWriteMarkdown: true
    )

    func testFullCapabilitiesAllowEverything() {
        let editing = EditingCapabilities.full

        XCTAssertTrue(editing.canManageNotebooks)
        XCTAssertTrue(editing.canDraw)
        XCTAssertTrue(editing.canEditDiagrams)
        XCTAssertTrue(editing.canWriteMarkdown)
        XCTAssertTrue(editing.canAddPages)
        XCTAssertTrue(editing.canDeletePage(of: .drawing))
        XCTAssertTrue(editing.canDeletePage(of: .markdown))
        XCTAssertEqual(editing.coverStyles(current: .plain), CoverStyle.allCases)
    }

    func testWithoutDrawingStrokesAndTheDrawnCoverAreHidden() {
        XCTAssertTrue(withoutDrawing.canAddDrawingPages)
        XCTAssertFalse(withoutDrawing.canDeletePage(of: .drawing))
        XCTAssertTrue(withoutDrawing.canDeletePage(of: .markdown))
        XCTAssertEqual(withoutDrawing.coverStyles(current: .label), [.plain, .label, .spine])
    }

    func testADrawnCoverIsKeptEvenWhereItCannotBeRedrawn() {
        XCTAssertTrue(withoutDrawing.coverStyles(current: .drawn).contains(.drawn))
    }

    func testWithNothingAllowedNoPageCanBeAdded() {
        let editing = EditingCapabilities(
            canManageNotebooks: false, canDraw: false, canEditDiagrams: false, canWriteMarkdown: false
        )

        XCTAssertFalse(editing.canAddPages)
        XCTAssertFalse(editing.canEditDrawingPages)
        XCTAssertFalse(editing.canDeletePage(of: .markdown))
    }
}
