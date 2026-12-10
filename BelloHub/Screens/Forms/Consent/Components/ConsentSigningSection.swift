//
//  ConsentSigningSection.swift
//  BelloHub
//

import SwiftUI

/// How the client signs (D191, D227; canvas F5a, F5b): the full name and the finger signature always; initials on
/// every page beside a document; the selfie by her profession's rule; and a separate image-use tick in her own words,
/// which the client may leave unticked and still sign.
struct ConsentSigningSection: View {
    @Bindable var viewModel: ConsentEditorViewModel

    var body: some View {
        Section {
            alwaysRow("consentEditor.name", identifier: "consentEditor.name")
            alwaysRow("consentEditor.signature", identifier: "consentEditor.signature")
            if viewModel.showsInitials {
                toggle(
                    "consentEditor.initials", hint: "consentEditor.initials.hint", isOn: $viewModel.asksInitials,
                    identifier: "consentEditor.initials"
                )
            }
            toggle(
                "consentEditor.selfie", hint: "consentEditor.selfie.hint", isOn: $viewModel.asksSelfie,
                identifier: "consentEditor.selfie"
            )
            .disabled(viewModel.isSelfieLocked)
            toggle(
                "consentEditor.imageUse", hint: "consentEditor.imageUse.hint", isOn: $viewModel.asksImageUse,
                identifier: "consentEditor.imageUse"
            )
            if viewModel.asksImageUse { imageUseField }
        } header: {
            FieldHeader("consentEditor.signing.title")
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
        } footer: {
            footer
        }
    }

    private func alwaysRow(_ title: LocalizedStringKey, identifier: String) -> some View {
        HStack(spacing: Spacing.row) {
            Text(title)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("consentEditor.signature.always")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(minHeight: 52)
        .padding(.horizontal, Spacing.md)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private func toggle(
        _ title: String.LocalizationValue, hint: String.LocalizationValue, isOn: Binding<Bool>, identifier: String
    ) -> some View {
        ToggleRow(
            title: String(interface: LocalizedStringResource(title)),
            subtitle: String(interface: LocalizedStringResource(hint)), isOn: isOn, identifier: identifier
        )
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
    }

    /// Her own words for the tick (D55: Bello Hub writes none), as the client will read them.
    private var imageUseField: some View {
        TextField(
            String(interface: LocalizedStringResource("consentEditor.imageUse.field")), text: $viewModel.imageUseText,
            prompt: Text("consentEditor.imageUse.prompt"), axis: .vertical
        )
        .font(Typography.callout)
        .lineLimit(2...6)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .accessibilityIdentifier("consentEditor.imageUseField")
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if viewModel.lacksImageUseWords {
                note(Text("consentEditor.imageUse.missing"), color: Palette.coralText)
                    .accessibilityIdentifier("consentEditor.imageUseIssue")
            }
            if viewModel.isSelfieLocked {
                note(Text("consentEditor.selfie.locked"))
                    .accessibilityIdentifier("consentEditor.selfieLocked")
            }
            note(Text("consentEditor.selfie.sealed"))
            if viewModel.makesNewVersion {
                note(Text("consentEditor.newVersion"))
                    .accessibilityIdentifier("consentEditor.newVersion")
            }
            if let message = viewModel.errorMessage {
                note(Text(verbatim: message), color: Palette.coralText)
                    .accessibilityIdentifier("consentEditor.error")
            }
        }
    }

    private func note(_ text: Text, color: Color = Palette.ink2) -> some View {
        text
            .font(Typography.footnote)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }
}
