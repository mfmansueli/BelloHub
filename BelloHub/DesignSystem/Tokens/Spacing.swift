//
//  Spacing.swift
//  BelloHub
//

import SwiftUI

enum Spacing {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    /// Inside a row, between its icon and its text.
    static let row: CGFloat = 12
    static let md: CGFloat = 16
    /// Side margin of every screen.
    static let gutter: CGFloat = 20
    static let lg: CGFloat = 24
    /// Between the sections of a screen.
    static let section: CGFloat = 24
    static let xl: CGFloat = 32
    /// Minimum touch target (CLAUDE.md section 5).
    static let touchTarget: CGFloat = 44
    /// The glove size: every control of the treatment flow and the camera answers in at least this (used with gloves
    /// on; accessibility-excellence.md 2.5.5, `ReachSize.glove` in the audits).
    static let gloveTarget: CGFloat = 56

    /// The smallest a control answers at this control size: the glove size under `.controlSize(.large)` (the treatment
    /// flow and the camera), the touch target everywhere else. Every control that grows with gloves asks here.
    static func target(for controlSize: ControlSize) -> CGFloat {
        controlSize >= .large ? gloveTarget : touchTarget
    }
}
