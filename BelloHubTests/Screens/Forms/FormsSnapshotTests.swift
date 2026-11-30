//
//  FormsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Her forms' rows and cards (FORMS-A) in every snapshot cell (ComponentSnapshot): the library row with its responses
/// badge, the template row with Use and the Pro badge, an answer with a value per indicator, and a range with its
/// steppers, with the longest words each language gives them.
@MainActor
@Suite("Forms snapshots")
struct FormsSnapshotTests {
    private static func longForm() -> CustomForm {
        var form = makeSkinForm()
        form.title = "Skin follow-up after the second chemical peel session"
        return form
    }

    @Test("The library and template rows fit in every language, theme, text size and width")
    func rows() async {
        await ComponentSnapshot("FormRows")
            .state("her form, responses") { _ in
                FormLibraryRow(form: Self.longForm(), responses: 12)
            }
            .state("template, needs Pro") { _ in
                FormTemplateRow(
                    template: FormTemplate(key: "skinFollowUp", professions: [], form: Self.longForm()), needsPro: true
                )
            }
            .sweep()
    }

    @Test("An answer with values and a range card fit in every language, theme, text size and width")
    func editors() async {
        await ComponentSnapshot("FormEditors")
            .state("answer, two indicators") { _ in
                FormOptionCard(
                    option: .constant(makeOption(12, "A bit tight after cleansing", total: 1, hydration: 3)),
                    number: 2, isYesNo: false,
                    indicators: [
                        FormIndicator(id: totalID, name: "Total"), FormIndicator(id: hydrationID, name: "Hydration")
                    ],
                    canDelete: true, onDelete: {}
                )
            }
            .state("middle range") { _ in
                FormRangeCard(
                    range: .constant(FormRange(start: 4, name: "Needs hydration", note: "Start with a facial.")),
                    index: 1, ranges: makeRanges([0, 4, 8]), onMove: { _ in }, onDelete: {}
                )
            }
            .sweep()
    }
}
