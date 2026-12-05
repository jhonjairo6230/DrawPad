import XCTest
@testable import DrawPad

final class DeviceProfileTests: XCTestCase {
    func testTheIPhoneDrawsWithTheFingerAndFitsPagesToItsWidth() {
        XCTAssertTrue(DeviceProfile.phone.drawsWithFingerByDefault)
        XCTAssertTrue(DeviceProfile.phone.fitsPagesToWidth)
        XCTAssertTrue(DeviceProfile.phone.usesCompactToolbar)
    }

    func testTheIPadKeepsThePencilOnlyAndTheFullToolbar() {
        XCTAssertFalse(DeviceProfile.tablet.drawsWithFingerByDefault)
        XCTAssertFalse(DeviceProfile.tablet.fitsPagesToWidth)
        XCTAssertFalse(DeviceProfile.tablet.usesCompactToolbar)
    }

    @MainActor
    func testFingerDrawingStartsAsTheProfileSays() {
        XCTAssertTrue(CanvasPreferences(isFingerDrawingEnabled: true).isFingerDrawingEnabled)
        XCTAssertFalse(CanvasPreferences().isFingerDrawingEnabled)
    }
}
