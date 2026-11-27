//
//  ReachSize.swift
//  BelloHubUITests
//

import CoreGraphics

/// The smallest side a control she taps may have (accessibility-excellence.md section 4, WCAG 2.5.5 and 2.5.8).
enum ReachSize: CGFloat {
    /// The week grid's visit blocks: WCAG 2.5.8's 24 pt, with the 44 pt week list one tap away (the AAA "equivalent").
    case grid = 24
    /// Everywhere else: Apple's 44 pt and WCAG 2.5.5.
    case standard = 44
    /// The treatment flow and the camera, used with gloves on.
    case glove = 56
}
