import XCTest
@testable import ConvertCore

final class ExtraToolsTests: XCTestCase {
    func testRC() {
        let r = RCTimeConstant.calculate(ohms: 1_000, farads: 1e-6)!
        XCTAssertEqual(r.tau, 0.001, accuracy: 1e-12)
        XCTAssertEqual(r.t99, 0.005, accuracy: 1e-12)
    }

    func testLC() {
        let f = LCResonance.frequencyHz(henries: 1e-3, farads: 1e-6)!
        XCTAssertEqual(f, 1 / (2 * .pi * sqrt(1e-9)), accuracy: 1e-3)
    }

    func testOpAmp() {
        XCTAssertEqual(OpAmpGain.gain(config: .nonInverting, rFeedback: 9_000, rGroundOrIn: 1_000)!, 10, accuracy: 1e-9)
        XCTAssertEqual(OpAmpGain.gain(config: .inverting, rFeedback: 10_000, rGroundOrIn: 1_000)!, -10, accuracy: 1e-9)
    }

    func testWheatstoneBalanced() {
        let r = Wheatstone.calculate(vin: 5, r1: 1000, r2: 1000, r3: 1000, rx: 1000)!
        XCTAssertEqual(r.vout, 0, accuracy: 1e-9)
        XCTAssertEqual(r.balancedRx, 1000, accuracy: 1e-9)
    }

    func testRMS() {
        let s = RMSPeak.fromPeak(10, kind: .sine)!
        XCTAssertEqual(s.rms, 10 / sqrt(2), accuracy: 1e-9)
        XCTAssertEqual(s.peakToPeak, 20, accuracy: 1e-9)
    }

    func testResistorNetwork() {
        XCTAssertEqual(ResistorNetworkQuick.parallel([100, 100])!, 50, accuracy: 1e-9)
        XCTAssertEqual(ResistorNetworkQuick.series([10, 20, 30])!, 60, accuracy: 1e-9)
    }

    func testRGBHex() {
        let c = RGBHex.fromHex("#FF8800")!
        XCTAssertEqual(c.r, 255)
        XCTAssertEqual(c.g, 136)
        XCTAssertEqual(RGBHex.toHex(r: 255, g: 136, b: 0), "#FF8800")
    }

    func testBMIFuelCook() {
        let b = BMI.calculate(weightKg: 70, heightM: 1.75)!
        XCTAssertEqual(b.bmi, 70 / (1.75 * 1.75), accuracy: 1e-9)
        XCTAssertEqual(FuelEconomy.mpg(fromLPer100km: 8)!, 235.214583 / 8, accuracy: 1e-6)
        XCTAssertEqual(CookingScale.scale(amount: 100, originalServings: 4, newServings: 6)!, 150, accuracy: 1e-9)
    }

    func testPCBAndLEDString() {
        let w = PCBTraceWidth.widthMils(currentAmps: 1, thicknessOz: 1, tempRiseC: 10)!
        XCTAssertGreaterThan(w.widthMils, 0)
        let led = LEDString.seriesResistor(supplyVolts: 12, ledCount: 3, forwardVolts: 2, forwardCurrentAmps: 0.02)!
        XCTAssertEqual(led.resistorOhms, 300, accuracy: 1e-9)
    }
}
