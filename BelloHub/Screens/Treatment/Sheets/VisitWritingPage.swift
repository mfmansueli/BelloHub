//
//  VisitWritingPage.swift
//  BelloHub
//

import SwiftUI

/// Where every written field of the visit is written (D163, R8): the field's name, her words large, "only you see
/// this", and above the keyboard Previous and Next through the written fields. A page of its own, so the keyboard
/// never hides the line or its bottom bar; every letter is in the draft at once.
struct VisitWritingPage: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    @State var writing: VisitWriting
    /// The allergies, which never leave the screen while she registers.
    let alert: String?

    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                if let place = writing.current {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        if let alert { VisitAlertLine(text: alert) }
                        Text(verbatim: place.name)
                            .font(Typography.metaStrong)
                            .foregroundStyle(Palette.ink2)
                            .accessibilityAddTraits(.isHeader)
                        field(place)
                        if place.isPrivate { FooterNote(text: "visitForm.write.private", icon: .lock) }
                    }
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .motionSwap(place.key)
                }
            }
            .background(Palette.bg)
            .navigationTitle(Text("visitForm.navTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .onAppear { isFocused = true }
        .accessibilityIdentifier("visitWriting")
    }

    private func field(_ place: VisitWriting.Place) -> some View {
        TextField(text: binding(place.key), prompt: Text.prompt("visitForm.write.prompt"), axis: .vertical) {
            Text(verbatim: place.name)
        }
        .font(Typography.subtitle)
        .foregroundStyle(Palette.ink)
        .lineLimit(4...)
        .focused($isFocused)
        .privacySensitive()
        .accessibilityIdentifier("treatmentFlow.form.field.\(place.key)")
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton { dismiss() }
                .accessibilityIdentifier("visitWriting.doneButton")
        }
        ToolbarItemGroup(placement: .keyboard) {
            Button { go(to: writing.previous) } label: { Text("visitForm.write.previous") }
                .disabled(writing.previous == nil)
                .accessibilityIdentifier("visitWriting.previousButton")
            Spacer()
            Button { go(to: writing.next) } label: { Text("visitForm.bar.next").font(Typography.bodyStrong) }
                .disabled(writing.next == nil)
                .tint(Palette.accent)
                .accessibilityIdentifier("visitWriting.nextButton")
        }
    }

    private func go(to place: VisitWriting.Place?) {
        guard let place else { return }
        writing.key = place.key
        isFocused = true
    }

    private func binding(_ key: String) -> Binding<String> {
        Binding(get: { viewModel.draft.value(for: key) }, set: { viewModel.set($0, for: key) })
    }
}
