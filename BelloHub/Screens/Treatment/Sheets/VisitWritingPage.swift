//
//  VisitWritingPage.swift
//  BelloHub
//

import SwiftUI

/// Where every written field of the visit is written (D163, R8): the field's name, her words large, the live line
/// that says where they are read again (CV-DU4, CV-NT1: `NotePlace.visit`, and "Only you see it." on a private field),
/// and above the keyboard Previous and Next through the written fields. A page of its own, so the keyboard never hides
/// the line or its bottom bar; every letter is in the draft at once, so it closes with the system X and no ✓ (MR-R4),
/// on the client's mist.
struct VisitWritingPage: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    @State var writing: VisitWriting
    /// The allergies, which never leave the screen while she registers.
    let alert: String?

    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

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
                        StatusLine(text: Text(verbatim: appearsIn(place)), icon: place.isPrivate ? .lock : nil)
                            .accessibilityIdentifier("visitWriting.appearsIn")
                    }
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .motionSwap(place.key)
                }
            }
            .onClientMist(viewModel.clientID)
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
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
                .accessibilityIdentifier("visitWriting.closeButton")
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

    /// "Shows in: this visit, and in “Last time” at the next one. Only you see it."
    private func appearsIn(_ place: VisitWriting.Place) -> String {
        var parts = [NotePlace.visit.appearsIn]
        if place.isPrivate { parts.append(LocalizedStringResource("appointment.note.onlyYou")) }
        for index in parts.indices { parts[index].locale = locale }
        return parts.map { String(localized: $0) }.joined(separator: " ")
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
