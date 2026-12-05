//
//  AvatarPalette.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The eight gradient pairs of an avatar's initials (D159, canvas ideias-2026-12, option 1A): two colors from the top
/// leading to the bottom trailing corner, named after both. Four pairs made neighbors in a list look the same. The pair
/// is chosen by a stable hash of the id, so a person keeps the same color across launches and devices.
enum AvatarPalette: Int, CaseIterable {
    case violetBlue
    case redPlum
    case tealBlue
    case amberRed
    case plumViolet
    case greenTeal
    case slateBlue
    case mauveAmber

    var start: Color {
        switch self {
        case .violetBlue: Color(light: 0xDCCBFF, dark: 0x4B2E83)
        case .redPlum: Color(light: 0xFFC9C2, dark: 0x8A2F2A)
        case .tealBlue: Color(light: 0xB8ECE9, dark: 0x0E5A5C)
        case .amberRed: Color(light: 0xFFDFA8, dark: 0x7A4A0C)
        case .plumViolet: Color(light: 0xFFC3E3, dark: 0x7E2465)
        case .greenTeal: Color(light: 0xC2EED0, dark: 0x1F5E38)
        case .slateBlue: Color(light: 0xD3DAEC, dark: 0x39435E)
        case .mauveAmber: Color(light: 0xEFC9EE, dark: 0x5C2A5E)
        }
    }

    var end: Color {
        switch self {
        case .violetBlue: Color(light: 0xBFDCFF, dark: 0x1F4E8C)
        case .redPlum: Color(light: 0xFFC3E3, dark: 0x7A2460)
        case .tealBlue: Color(light: 0xBFDCFF, dark: 0x1E4A86)
        case .amberRed: Color(light: 0xFFC9C2, dark: 0x8A2F2A)
        case .plumViolet: Color(light: 0xDCCBFF, dark: 0x4B2E83)
        case .greenTeal: Color(light: 0xB8ECE9, dark: 0x0E5A5C)
        case .slateBlue: Color(light: 0xBFDCFF, dark: 0x1F4E8C)
        case .mauveAmber: Color(light: 0xFFDFA8, dark: 0x7A4A0C)
        }
    }

    /// Initials color: 4.5:1 or more on both ends of the gradient in every appearance, 7:1 with Increase Contrast.
    var text: Color {
        switch self {
        case .violetBlue: Color(light: 0x2E1A66, dark: 0xF1EAFF, lightIncreased: 0x23144D, darkIncreased: 0xFFFFFF)
        case .redPlum: Color(light: 0x6E1438, dark: 0xFFE9EE, lightIncreased: 0x530F2A, darkIncreased: 0xFFFFFF)
        case .tealBlue: Color(light: 0x0A3F55, dark: 0xE3F6FF, lightIncreased: 0x082F40, darkIncreased: 0xFFFFFF)
        case .amberRed: Color(light: 0x6A2A0A, dark: 0xFFF0DF, lightIncreased: 0x502008, darkIncreased: 0xFFFFFF)
        case .plumViolet: Color(light: 0x551552, dark: 0xFFE9F7, lightIncreased: 0x40103E, darkIncreased: 0xFFFFFF)
        case .greenTeal: Color(light: 0x0C4535, dark: 0xE4FBEF, lightIncreased: 0x093428, darkIncreased: 0xFFFFFF)
        case .slateBlue: Color(light: 0x1F3160, dark: 0xEAF0FF, lightIncreased: 0x172548, darkIncreased: 0xFFFFFF)
        case .mauveAmber: Color(light: 0x56204A, dark: 0xFFEFE8, lightIncreased: 0x411838, darkIncreased: 0xFFFFFF)
        }
    }

    /// The thin light rim at the top of the circle. It takes the place of the white ring, which made a list heavy.
    static let rim = Color(uiColor: UIColor { traits in
        UIColor(white: 1, alpha: traits.userInterfaceStyle == .dark ? 0.35 : 0.9)
    })

    /// The soft shade at the bottom: darker in dark, lighter in light, so it only adds contrast under the initials.
    static let shade = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0, alpha: 0.14) : UIColor(white: 1, alpha: 0.28)
    })

    /// FNV-1a over the UTF-8 bytes. `hashValue` is seeded per process, so it cannot be used here.
    static func pair(for id: String) -> AvatarPalette {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in id.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        return allCases[Int(hash % UInt64(allCases.count))]
    }
}
