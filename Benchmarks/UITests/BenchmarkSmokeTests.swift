import XCTest

final class BenchmarkSmokeTests: XCTestCase {
    func testAutomatedProtocolCompletesWithBothRenderers() {
        let app = XCUIApplication()
        app.launchArguments = ["--smoke", "--autostart", "--run-id=ui-smoke"]
        app.launch()
        let status = app.staticTexts["benchmark-status"]
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        let done = NSPredicate(format: "label == %@", "This pass is saved")
        expectation(for: done, evaluatedWith: status)
        waitForExpectations(timeout: 45)
    }
}

final class RendererStudyTests: XCTestCase {
    // Hosted simulator taps can take seconds to settle. Require this exact renderer's
    // playback state, then still verify that the overlay accepted a real tap in flight.
    private func waitForFlight(_ scenario: String, in app: XCUIApplication) {
        let playing = NSPredicate(format: "label BEGINSWITH %@", scenario + " • ")
        expectation(for: playing, evaluatedWith: app.staticTexts["study-status"])
        waitForExpectations(timeout: 30)
    }

    func testStartupInterruptionDoesNotPoisonMeasurements() {
        let app = XCUIApplication()
        app.launchArguments = ["--study=emitter-180", "--study-rounds=1", "--autostart",
                               "--run-id=prestart-interruption", "--study-prestart-interruption"]
        app.launch()
        let status = app.staticTexts["study-status"]
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        expectation(for: NSPredicate(format: "label == %@", "Comparison saved"), evaluatedWith: status)
        waitForExpectations(timeout: 45)
    }

    func testInterruptionDuringMeasurementIsStillRejected() {
        let app = XCUIApplication()
        app.launchArguments = ["--study=emitter-180", "--study-rounds=1", "--autostart",
                               "--run-id=active-interruption", "--study-interrupt-during-trial"]
        app.launch()
        let status = app.staticTexts["study-status"]
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        expectation(for: NSPredicate(format: "label CONTAINS %@", "the study was interrupted"), evaluatedWith: status)
        waitForExpectations(timeout: 45)
        XCTAssertNotEqual(status.label, "Comparison saved")
    }

    func testAllRenderersCompleteAndCleanUp() {
        let app = XCUIApplication()
        app.launchArguments = ["--study=paper-720,layers-720,emitter-720,emitter-3d-720", "--study-rounds=1", "--autostart", "--run-id=study-ui-smoke"]
        app.launch()
        let status = app.staticTexts["study-status"]
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        expectation(for: NSPredicate(format: "label == %@", "Comparison saved"), evaluatedWith: status)
        waitForExpectations(timeout: 105)
    }

    func testShuffleChangesMixButReplayKeepsIt() {
        let app = XCUIApplication()
        app.launchArguments = ["--visual-review", "--study=emitter-3d-720"]
        app.launch()
        let shuffle = app.buttons["study-shuffle"]
        XCTAssertTrue(shuffle.waitForExistence(timeout: 10))
        let seed = app.staticTexts["study-seed"]
        XCTAssertTrue(seed.label.contains("1001"))
        shuffle.tap()
        XCTAssertTrue(seed.label.contains("1002"))
        app.buttons["study-replay"].tap()
        XCTAssertTrue(seed.label.contains("1002"))
    }

    func testOpeningAppNormallyShowsVisualReview() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["study-replay"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["study-picker"].label.contains("Native particles"))
    }

    func testVisualReviewCanStopReplayAndSwitchAutomatically() {
        let app = XCUIApplication()
        app.launchArguments = ["--visual-review", "--study-interaction-test", "--study=emitter-720,paper-720"]
        app.launch()
        let replay = app.buttons["study-replay"]
        XCTAssertTrue(replay.waitForExistence(timeout: 10))
        replay.tap()
        app.buttons["study-stop"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.staticTexts["study-status"].label.contains("Animation stopped"))
        replay.tap()
        waitForFlight("emitter-720", in: app)
        app.buttons["study-tap"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertEqual(app.staticTexts["study-active-taps"].label, "Taps during flight: 1")
        app.buttons["study-next"].tap()
        waitForFlight("paper-720", in: app)
        app.buttons["study-tap"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertEqual(app.staticTexts["study-active-taps"].label, "Taps during flight: 2")
    }

    func testAllRendererOverlaysPassThroughRealTapsAndScrolling() {
        let app = XCUIApplication()
        let scenarios = ["paper-720", "layers-720", "emitter-720", "emitter-3d-720"]
        app.launchArguments = ["--visual-review", "--study-interaction-test", "--study=" + scenarios.joined(separator: ",")]
        app.launch()
        XCTAssertTrue(app.buttons["study-replay"].waitForExistence(timeout: 10))
        for (index, scenario) in scenarios.enumerated() {
            app.buttons["study-replay"].tap()
            waitForFlight(scenario, in: app)
            // Do not let XCTest wait until the flight ends before performing the interaction.
            app.buttons["study-tap"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            let tap = app.buttons["study-tap"]
            XCTAssertEqual(tap.label, "Tap test: \(index + 1)")
            XCTAssertEqual(app.staticTexts["study-active-taps"].label, "Taps during flight: \(index + 1)")
            let scroll = app.scrollViews["study-scroll"]
            scroll.swipeUp()
            scroll.swipeUp()
            XCTAssertTrue(app.staticTexts["study-scroll-end"].isHittable)
            if index + 1 < scenarios.count { app.buttons["study-next"].tap() }
        }
    }
}


final class NativeEmissionTests: XCTestCase {
    /// Counts visible cannon columns from actual display screenshots, not the
    /// model's requested population. Probe controls are white and outside the ROI.
    private func cannons(in screenshot: XCUIScreenshot) -> Set<Int> {
        guard let image = screenshot.image.cgImage else { return [] }
        let width = 300, height = 650
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        var counts = [Int](repeating: 0, count: 5)
        for y in 160..<620 { for x in 0..<width {
            let offset = (y * width + x) * 4
            let r = Int(bytes[offset]), g = Int(bytes[offset + 1]), b = Int(bytes[offset + 2])
            if max(r, g, b) > 100 && max(r, g, b) - min(r, g, b) > 65 { counts[min(4, x / 60)] += 1 }
        } }
        return Set(counts.indices.filter { counts[$0] > 15 })
    }
    private func fireAndObserve(_ app: XCUIApplication, name: String) -> Set<Int> {
        app.buttons["probe-fire"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        var visible: Set<Int> = []
        var captures: [XCUIScreenshot] = []
        for _ in 0..<10 {
            let screenshot = app.screenshot()
            captures.append(screenshot)
            visible.formUnion(cannons(in: screenshot))
            if visible.count == 5 {
                let attachment = XCTAttachment(screenshot: screenshot)
                attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
                break
            }
            Thread.sleep(forTimeInterval: 0.12)
        }
        if visible.count != 5 {
            for (index, screenshot) in captures.enumerated() {
                let attachment = XCTAttachment(screenshot: screenshot)
                attachment.name = "\(name) incomplete frame \(index)"
                attachment.lifetime = .keepAlways; add(attachment)
            }
        }
        return visible
    }
    func testAllFiveNativeCannonsAppearAt5760IncludingDelayedCommitAndReplay() {
        for (scenario, stall) in [("stress-emitter-5760", "0"), ("stress-emitter-3d-5760", "350")] {
            let app = XCUIApplication()
            app.launchArguments = ["--visual-review", "--emission-probe", "--study=" + scenario, "--native-stall-ms=" + stall]
            app.launch()
            XCTAssertTrue(app.buttons["probe-fire"].waitForExistence(timeout: 10))
            for round in 0..<3 {
                XCTAssertEqual(fireAndObserve(app, name: "\(scenario) replay \(round)"), Set(0..<5))
            }
            app.terminate()
        }
    }
    func testNativeRendersEveryRequestedParticleIn5760SlotGrid() {
        let app = XCUIApplication()
        app.launchArguments = ["--visual-review", "--emission-probe", "--emission-grid", "--study=stress-emitter-5760"]
        app.launch()
        XCTAssertTrue(app.buttons["probe-fire"].waitForExistence(timeout: 10))
        let surface = app.otherElements["probe-surface"].frame
        app.buttons["probe-fire"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        var visible: Set<Int> = []
        for _ in 0..<10 {
            let screenshot = app.screenshot(), image = screenshot.image.cgImage!
            let width = image.width, height = image.height, scale = Double(width) / app.frame.width
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            bytes.withUnsafeMutableBytes { buffer in
                let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                    bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            }
            for index in 0..<5760 where !visible.contains(index) {
                let column = (Double(index % 60) + 0.5) / 60.0
                let row = (Double(index / 60) + 0.5) / 96.0
                let pointX = Double(surface.minX) + column * Double(surface.width)
                let pointY = Double(surface.minY) + (0.2 + row * 0.6) * Double(surface.height)
                let x = Int(pointX * scale), y = Int(pointY * scale)
                for yy in max(0,y-3)...min(height-1,y+3) { for xx in max(0,x-3)...min(width-1,x+3) {
                    let offset = (yy * width + xx) * 4
                    if max(bytes[offset], bytes[offset+1], bytes[offset+2]) > 70 { visible.insert(index) }
                } }
            }
            if visible.count == 5760 {
                let attachment = XCTAttachment(screenshot: screenshot)
                attachment.name = "All 5760 native slots visible"; attachment.lifetime = .keepAlways; add(attachment)
                break
            }
            Thread.sleep(forTimeInterval: 0.12)
        }
        XCTAssertEqual(visible.count, 5760, "Check actual occupied pixels, not requested native birth rates")
    }
    func testExpiredLegacyBirthWindowIsMissingBesideLiveReference() {
        let app = XCUIApplication()
        app.launchArguments = ["--visual-review", "--emission-probe", "--study=stress-emitter-5760", "--native-legacy-clock", "--native-stall-ms=150"]
        app.launch()
        XCTAssertTrue(app.buttons["probe-fire"].waitForExistence(timeout: 10))
        let visible = fireAndObserve(app, name: "Legacy negative control")
        XCTAssertFalse(visible.contains(0), "The negative control must detect a missed cannon, not just count requested particles")
        XCTAssertTrue(visible.contains(4), "The live reference must be visible; an entirely empty capture is not a valid control")
    }
}
