import XCTest

final class KeyboardTests: XCTestCase {
    // Dedicated simulator only. Enable AlifboX in Settings before running.
    func testTyping() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let sample = app.descendants(matching: .any)["sample"].firstMatch
        XCTAssertTrue(sample.waitForExistence(timeout: 15))
        sample.tap()
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 12), "Show the software keyboard in Simulator")
        func key(_ id: String) -> XCUIElement {
            app.descendants(matching: .any)["ax." + id].firstMatch
        }
        // AlifboX may be several keyboards away, and iOS shows a one-time "Continue" tip over the keys.
        // The tip text also holds a small "Next keyboard" glyph, so tap only the full-size key.
        let globes = app.buttons.matching(identifier: "Next keyboard")
        let tip = app.buttons["Continue"].firstMatch
        for _ in 0..<6 where !key("space").waitForExistence(timeout: 3) {
            if tip.exists { tip.tap(); continue }
            globes.allElementsBoundByIndex.first { $0.frame.height > 40 }?.tap()
        }
        if tip.waitForExistence(timeout: 2) { tip.tap() }
        XCTAssertTrue(key("space").waitForExistence(timeout: 8), "Select AlifboX with the globe key")
        for id in ["c","h","o","y","space","s","h","a","x","delete","h","a","r","space",
                   "shift","G‘","i","sh","t","space","toggle","c","h","o","y","space"] {
            key(id).tap()
        }
        let ready = NSPredicate(format: "value == %@", "çoy şahar Ğişt choy ")
        let check = expectation(for: ready, evaluatedWith: sample)
        wait(for: [check], timeout: 5)
        key("toggle").tap()
        let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        image.lifetime = .keepAlways
        add(image)
    }
}
