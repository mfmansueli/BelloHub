//
//  ColorDifference.swift
//  BelloHubTests
//

import Foundation

/// CIELAB (D65) and the CIEDE2000 color difference (Sharma, Wu and Dalal 2005). Test-only.
enum ColorDifference {
    static func lab(linearRGB rgb: [Double]) -> [Double] {
        let xn = (0.4124564 * rgb[0] + 0.3575761 * rgb[1] + 0.1804375 * rgb[2]) / 0.95047
        let yn = 0.2126729 * rgb[0] + 0.7151522 * rgb[1] + 0.0721750 * rgb[2]
        let zn = (0.0193339 * rgb[0] + 0.1191920 * rgb[1] + 0.9503041 * rgb[2]) / 1.08883
        func curve(_ value: Double) -> Double {
            value > 216 / 24_389 ? cbrt(value) : (24_389 / 27 * value + 16) / 116
        }
        return [116 * curve(yn) - 16, 500 * (curve(xn) - curve(yn)), 200 * (curve(yn) - curve(zn))]
    }

    static func ciede2000(_ first: [Double], _ second: [Double]) -> Double {
        // The published formula, kept in its own notation so it can be checked against the paper line by line.
        let (l1, a1, b1) = (first[0], first[1], first[2])
        let (l2, a2, b2) = (second[0], second[1], second[2])
        let meanC = (hypot(a1, b1) + hypot(a2, b2)) / 2
        let gFactor = 0.5 * (1 - sqrt(pow(meanC, 7) / (pow(meanC, 7) + pow(25, 7))))
        let a1p = (1 + gFactor) * a1
        let a2p = (1 + gFactor) * a2
        let c1p = hypot(a1p, b1)
        let c2p = hypot(a2p, b2)
        let h1p = hueDegrees(a1p, b1)
        let h2p = hueDegrees(a2p, b2)
        let deltaL = l2 - l1
        let deltaC = c2p - c1p
        var deltaHue = 0.0
        if c1p * c2p != 0 {
            deltaHue = h2p - h1p
            if deltaHue > 180 { deltaHue -= 360 } else if deltaHue < -180 { deltaHue += 360 }
        }
        let deltaH = 2 * sqrt(c1p * c2p) * sin(radians(deltaHue / 2))
        let meanL = (l1 + l2) / 2
        let meanCp = (c1p + c2p) / 2
        var meanH = h1p + h2p
        if c1p * c2p != 0 {
            meanH = abs(h1p - h2p) > 180 ? (h1p + h2p + 360) / 2 : (h1p + h2p) / 2
        }
        let tFactor = 1 - 0.17 * cos(radians(meanH - 30)) + 0.24 * cos(radians(2 * meanH))
            + 0.32 * cos(radians(3 * meanH + 6)) - 0.20 * cos(radians(4 * meanH - 63))
        let deltaTheta = 30 * exp(-pow((meanH - 275) / 25, 2))
        let rc = 2 * sqrt(pow(meanCp, 7) / (pow(meanCp, 7) + pow(25, 7)))
        let sl = 1 + 0.015 * pow(meanL - 50, 2) / sqrt(20 + pow(meanL - 50, 2))
        let sc = 1 + 0.045 * meanCp
        let sh = 1 + 0.015 * meanCp * tFactor
        let rt = -sin(radians(2 * deltaTheta)) * rc
        let terms = pow(deltaL / sl, 2) + pow(deltaC / sc, 2) + pow(deltaH / sh, 2)
        return sqrt(terms + rt * (deltaC / sc) * (deltaH / sh))
    }

    private static func hueDegrees(_ aValue: Double, _ bValue: Double) -> Double {
        guard aValue != 0 || bValue != 0 else { return 0 }
        let degrees = atan2(bValue, aValue) * 180 / .pi
        return degrees < 0 ? degrees + 360 : degrees
    }

    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
}
