import XCTest

@_spi(Testing) @testable import PaperConfetti

final class ConfettiLaunchCurveTests: XCTestCase {
    private func pop(_ curve: ConfettiMotion.LaunchCurve) -> ConfettiBurst {
        var motion = ConfettiMotion(launchDuration: 0.65...0.65, flutter: 0)
        motion.launchCurve = curve
        return ConfettiBurst(
            cannons: [.init(x: 12, y: 700, delay: 0.45, count: 40, angle: 62, spread: 35)],
            seed: 171211, radius: 382, fall: 874, fallSpeedRange: 1.75...2.45, motion: motion)
    }

    func testDefaultPopUsesBriskEvenWhenSpeedIsCustomized() {
        let burst = ConfettiBurst(cannons: [.init(x: 100, y: 500)], seed: 42)
        XCTAssertEqual(burst.motion.launchCurve, .brisk)
        XCTAssertEqual(ConfettiMotion(launchSpeedMultiplier: 1.1).launchCurve, .brisk)
        let pieces = burst.particles(paletteCount: 3)
        XCTAssertFalse(pieces.isEmpty)
        XCTAssertTrue(pieces.allSatisfy { $0.launchCurve == .brisk })
        #if canImport(UIKit)
        XCTAssertEqual(ConfettiConfiguration.festive.motion.launchCurve, .brisk)
        XCTAssertEqual(ConfettiConfiguration.subtle.motion.launchCurve, .brisk)
        #endif
    }

    func testNewCurvesPreserveLaunchAngleAndCarryMomentumThroughTheTurn() {
        var previous = pop(.parabolic).particles(paletteCount: 5)
        for curve in [ConfettiMotion.LaunchCurve.gentle, .glide, .brisk] {
            let pieces = pop(curve).particles(paletteCount: 5)
            XCTAssertEqual(pieces.count, 40)
            XCTAssertEqual(pieces, pop(curve).particles(paletteCount: 5))
            for (piece, prior) in zip(pieces, previous) {
                let top = piece.launchDuration
                let step = 0.000001
                let start = piece.position(at: step)
                let before = piece.position(at: top - step)
                let peak = piece.position(at: top)
                let after = piece.position(at: top + step)
                XCTAssertEqual((start.x - piece.x) / piece.dx, (start.y - piece.y) / piece.dy, accuracy: 1e-9)
                XCTAssertLessThan(piece.position(at: top * 0.25).y, prior.position(at: top * 0.25).y)
                XCTAssertEqual(peak.y, piece.y + piece.dy, accuracy: 1e-9)
                XCTAssertGreaterThan((peak.x - before.x) / step, 0)
                XCTAssertEqual((peak.x - before.x) / step, (after.x - peak.x) / step, accuracy: 0.001)
                XCTAssertEqual((peak.y - before.y) / step, (after.y - peak.y) / step, accuracy: 0.002)
                XCTAssertEqual(piece.endTime, prior.endTime)
                XCTAssertEqual(piece.position(at: piece.lifetime).x, piece.x + piece.dx, accuracy: 1e-9)
                XCTAssertEqual(piece.position(at: top + 0.5).y, prior.position(at: top + 0.5).y)
            }
            previous = pieces
        }
    }

    func testTrajectoriesNeverReverseDuringRiseOrPauseAtTheTop() {
        for curve in ConfettiMotion.LaunchCurve.allCases {
            for (rise, fall) in [(0.05, 2000.0), (0.65, 874.0), (4.0, 1.0)] {
                var burst = pop(curve)
                burst.motion.launchDuration = rise...rise
                burst.fall = fall
                burst.cannons[0].spread = .degrees(360)
                for p in burst.particles(paletteCount: 5) {
                    var last = p.position(at: 0)
                    for i in 1...100 {
                        let next = p.position(at: rise * Double(i) / 100)
                        XCTAssertGreaterThan((next.y - last.y) * p.dy, 0)
                        XCTAssertGreaterThanOrEqual((next.x - last.x) * p.dx, 0)
                        last = next
                    }
                    XCTAssertGreaterThan(p.position(at: rise + 0.01).y, last.y)
                }
            }
        }
    }

    func testShowersIgnoreLaunchCurves() {
        func shower(_ curve: ConfettiMotion.LaunchCurve) -> [ConfettiParticle] {
            var burst = pop(curve)
            burst.dropRegion = CGRect(x: 0, y: 0, width: 402, height: 874)
            burst.dropDuration = 1.8
            return burst.particles(paletteCount: 5)
        }
        let expected = shower(.parabolic)
        XCTAssertFalse(expected.isEmpty)
        for curve in ConfettiMotion.LaunchCurve.allCases {
            XCTAssertEqual(shower(curve), expected)
        }
    }

    #if canImport(UIKit)
    func testRenderedTrackSamplesBothSidesOfTheTurn() throws {
        for curve in [ConfettiMotion.LaunchCurve.gentle, .glide, .brisk] {
            let piece = try XCTUnwrap(pop(curve).particles(paletteCount: 5).first)
            let track = ConfettiTrack(piece)
            let i = try XCTUnwrap(track.times.firstIndex(of: piece.launchDuration))
            XCTAssertLessThanOrEqual(track.times[i + 1] - track.times[i - 1], 1.0 / 30 + 1e-9)
            XCTAssertLessThan(track.positions[i - 1].x, track.positions[i].x)
            XCTAssertGreaterThan(track.positions[i + 1].x, track.positions[i].x)
            XCTAssertGreaterThan(track.positions[i - 1].y, track.positions[i].y)
            XCTAssertGreaterThan(track.positions[i + 1].y, track.positions[i].y)
        }
    }
    #endif
}
