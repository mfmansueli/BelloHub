//
//  FormRequestSuggestionsSection.swift
//  BelloHub
//

import SwiftUI

/// The suggestions of her profession in the photo and file request sheet, as chips: a tap fills the words (and, for
/// photos, how to take them and how many, D199). She can always type her own. Nothing shows without suggestions. Out of
/// `FormRequestEditorSheet` so the sheet stays small.
struct FormRequestSuggestionsSection: View {
    @Binding var question: CustomFormQuestion
    let suggestions: FormRequestSuggestions
    /// The counts this request may ask for in this form.
    let counts: ClosedRange<Int>

    private var isPhoto: Bool { question.kind == .photoRequest }

    var body: some View {
        let chips = chips
        if !chips.isEmpty {
            Section {
                FlowLayout(spacing: Spacing.xs, lineSpacing: Spacing.xs) {
                    ForEach(chips, id: \.key) { chip in
                        Button(action: chip.apply) { Text(verbatim: chip.title) }
                            .buttonStyle(.belloChip(selected: CustomFormRules.trimmed(question.text) == chip.title))
                            .accessibilityIdentifier("formRequest.suggestion.\(chip.key)")
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            } header: {
                FieldHeader("formRequest.suggestions")
                    .textCase(nil)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
            }
        }
    }

    private struct Chip {
        let key: String
        let title: String
        let apply: () -> Void
    }

    private var chips: [Chip] {
        if isPhoto {
            return suggestions.photoPresets.map { preset in
                Chip(key: preset.key, title: preset.title) { apply(preset) }
            }
        }
        return suggestions.fileSuggestions.map { suggestion in
            Chip(key: suggestion.key, title: suggestion.title) {
                question = FormRequestLimits.applying(suggestion, to: question)
            }
        }
    }

    private func apply(_ preset: ProfessionPhotoPreset) {
        var updated = FormRequestLimits.applying(preset, to: question, in: [])
        // The preset's count, within what this request may ask for in this form.
        updated.photo?.count = FormRequestRules.clamped(preset.count, to: counts)
        question = updated
    }
}

#Preview {
    @Previewable @State var question = CustomFormQuestion(text: "", kind: .photoRequest)
    List {
        FormRequestSuggestionsSection(
            question: $question,
            suggestions: FormRequestSuggestions(photoPresets: [
                ProfessionPhotoPreset(key: "face", title: "Your face", details: "From the front, in daylight", count: 3)
            ]),
            counts: 1...4
        )
    }
}
