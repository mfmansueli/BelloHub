//
//  AlignmentTip.swift
//  BelloHub
//

import SwiftUI
import TipKit

/// How to line up with the earlier photo (D143h): the system's tip, pointing at its button, shown once and never again.
struct AlignmentTip: Tip {
    var title: Text { Text("treatmentFlow.camera.reference.toggle") }

    var message: Text? { Text("treatmentFlow.camera.reference.guide") }

    var options: [any TipOption] { [Tips.MaxDisplayCount(1)] }
}
