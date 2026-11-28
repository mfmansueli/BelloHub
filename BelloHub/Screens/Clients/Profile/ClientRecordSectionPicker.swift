//
//  ClientRecordSectionPicker.swift
//  BelloHub
//

import SwiftUI

/// Switches the record between History, Photos, Information and Documents: the shared segmented choice, which
/// VoiceOver reads as one control with its selected value, and which becomes the menu row whenever a section's word
/// would not fit its segment whole, in a long language or at the accessibility sizes (SEG-1).
struct ClientRecordSectionPicker: View {
    @Binding var selection: ClientRecordSection
    @Environment(\.locale) private var locale

    var body: some View {
        SegmentedChoiceRow(
            title: "clientRecord.section.label", selection: $selection, options: ClientRecordSection.allCases,
            label: { $0.title.resolved(in: locale) }, identifier: "clientRecord.sections",
            titleStyle: .menuOnly, placement: .inset
        )
    }
}
