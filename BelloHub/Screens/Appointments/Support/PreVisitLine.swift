//
//  PreVisitLine.swift
//  BelloHub
//

import SwiftUI

/// One thing worth knowing before a visit (`PreVisitLines`): its words say what it means, its dot only repeats it.
struct PreVisitLine: Identifiable {
    /// A warning asks for her attention; the rest only says.
    enum Tone {
        case warning
        case neutral
    }

    /// The step a line offers for what it misses.
    enum Step {
        case record(ClientHealthStart)
        case sendHealthForm
    }

    let id: String
    let tone: Tone
    let text: Text
    var step: Step?
}
