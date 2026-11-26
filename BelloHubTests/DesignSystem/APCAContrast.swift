//
//  APCAContrast.swift
//  BelloHubTests
//

import UIKit

/// APCA lightness contrast (Lc), the method WCAG 3 drafts propose (APCA-W3 0.0.98G-4g,
/// https://github.com/Myndex/apca-w3). Test-only and a report, never a gate (accessibility-excellence.md section 2.2):
/// it predicts the readability of thin and small text better than the WCAG 2 ratio, so its outliers go to the design
/// review. Positive Lc is dark text on a light background, negative is light on dark; the size of the number is what
/// matters.
enum APCAContrast {
    /// The "bronze" levels the report compares against.
    enum Level: Double, CaseIterable {
        /// Body text.
        case body = 75
        /// Other text: labels, captions, secondary lines.
        case text = 60
        /// Large text, icons and interface parts.
        case large = 45
    }

    static func lightness(text: UIColor, background: UIColor) -> Double {
        let textY = clamped(screenLuminance(of: text))
        let backgroundY = clamped(screenLuminance(of: background))
        guard abs(backgroundY - textY) >= 0.0005 else { return 0 }
        let output: Double
        if backgroundY > textY {
            let sapc = (pow(backgroundY, 0.56) - pow(textY, 0.57)) * 1.14
            output = sapc < 0.1 ? 0 : sapc - 0.027
        } else {
            let sapc = (pow(backgroundY, 0.65) - pow(textY, 0.62)) * 1.14
            output = sapc > -0.1 ? 0 : sapc + 0.027
        }
        return output * 100
    }

    /// APCA's simple 2.4 power curve (not the piecewise sRGB one).
    private static func screenLuminance(of color: UIColor) -> Double {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return 0.2126729 * pow(Double(red), 2.4) + 0.7151522 * pow(Double(green), 2.4)
            + 0.0721750 * pow(Double(blue), 2.4)
    }

    /// The soft clamp for near-black.
    private static func clamped(_ luminance: Double) -> Double {
        luminance > 0.022 ? luminance : luminance + pow(0.022 - luminance, 1.414)
    }
}
