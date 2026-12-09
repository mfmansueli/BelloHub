//
//  ConsentNewVersionSheet.swift
//  BelloHub
//

import SwiftUI

/// A24a (D228): what the client signs changed on a consent somebody already signed. Before the new version is saved
/// she sees how many signed an earlier one and chooses whether they are asked for the new one ("New version" on their
/// card before the visit, F15b). The old signatures stay kept with what they signed.
struct ConsentNewVersionSheet: View {
    let ask: ConsentNewVersionAsk
    let onSave: (Bool) -> Void
    @State private var asksAgain = true
    @Environment(\.dismiss) private var dismiss

    private var signedLine: LocalizedStringResource {
        let count = ask.signedEarlier
        return LocalizedStringResource(
            "consentNewVersion.signed",
            defaultValue: "What they sign changed. \(count) clients signed an earlier version."
        )
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ToggleRow(
                        title: String(interface: LocalizedStringResource("consentNewVersion.askAgain")),
                        subtitle: String(interface: LocalizedStringResource("consentNewVersion.askAgain.hint")),
                        isOn: $asksAgain, identifier: "consentNewVersion.askAgain"
                    )
                    .listRowBackground(Palette.surface)
                    .listRowInsets(EdgeInsets())
                } header: {
                    Text(signedLine)
                    .font(Typography.callout)
                    .foregroundStyle(Palette.ink)
                    .textCase(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.md, trailing: 0))
                    .accessibilityIdentifier("consentNewVersion.signed")
                } footer: {
                    Text("consentNewVersion.kept")
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Section {
                    Button {
                        onSave(asksAgain)
                    } label: {
                        Text(LocalizedStringResource(
                            "consentNewVersion.save", defaultValue: "Save version \(ask.version)"
                        ))
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.belloPrimary)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    .accessibilityIdentifier("consentNewVersion.save")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .navigationTitle(Text(LocalizedStringResource(
                "consentNewVersion.title", defaultValue: "Save version \(ask.version)?"
            )))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("consentNewVersion.close")
                }
            }
        }
        .presentationDetents([.medium, .large])
        .accessibilityIdentifier("consentNewVersion.sheet")
    }
}

#if DEBUG
#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        ConsentNewVersionSheet(ask: ConsentNewVersionAsk(version: 3, signedEarlier: 8)) { _ in }
    }
}
#endif
