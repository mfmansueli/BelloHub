//
//  ClientRecordSectionPicker.swift
//  BelloHub
//

import SwiftUI

/// Switches the record between History, Photos, Information and Documents. A native segmented control: four short
/// words fit an iPhone, and VoiceOver reads it as one control with its selected value. At the accessibility text
/// sizes four segments would truncate, so the same choice becomes the shared menu row, which grows with the text
/// (`MenuRow`, ROW-1).
struct ClientRecordSectionPicker: View {
    @Binding var selection: ClientRecordSection
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            MenuRow(
                title: "clientRecord.section.label", selection: $selection,
                value: selection.title.resolved(in: locale), minHeight: Spacing.touchTarget
            ) {
                options
            }
            .accessibilityIdentifier("clientRecord.sections")
        } else {
            Picker(selection: $selection) { options } label: { Text("clientRecord.section.label") }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("clientRecord.sections")
        }
    }

    private var options: some View {
        ForEach(ClientRecordSection.allCases) { section in
            Text(section.title.localized(in: locale)).tag(section)
        }
    }
}
