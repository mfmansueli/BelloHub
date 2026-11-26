//
//  ColorVision.swift
//  BelloHubTests
//

import UIKit

/// Simulates the three color-vision deficiencies (Machado, Oliveira and Fernandes 2009, severity 1.0: full
/// protanopia, deuteranopia and tritanopia) and measures how far apart two colors stay (CIEDE2000). Test-only.
enum ColorVision: String, CaseIterable, CustomStringConvertible {
    case typical
    case protanopia
    case deuteranopia
    case tritanopia

    var description: String { rawValue }

    /// The matrix in linear RGB.
    private var matrix: [[Double]] {
        switch self {
        case .typical: [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
        case .protanopia:
            [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]]
        case .deuteranopia:
            [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]]
        case .tritanopia:
            [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]]
        }
    }

    /// CIEDE2000 between `first` and `second` as this kind of vision sees them.
    func difference(_ first: UIColor, _ second: UIColor) -> Double {
        ColorDifference.ciede2000(lab(of: first), lab(of: second))
    }

    private func lab(of color: UIColor) -> [Double] {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let linear = [red, green, blue].map { channel -> Double in
            let value = Double(channel)
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        let simulated = matrix.map { row in min(1, max(0, zip(row, linear).map { $0 * $1 }.reduce(0, +))) }
        return ColorDifference.lab(linearRGB: simulated)
    }
}
