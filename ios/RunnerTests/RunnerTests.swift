import XCTest

class RunnerTests: XCTestCase {
  func testAppDisplayNameIsResolved() {
    let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
    XCTAssertFalse(name?.isEmpty ?? true)
    XCTAssertFalse(name?.contains("$(") ?? true)
  }
}
