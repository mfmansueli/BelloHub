//
//  VisitFormRowsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The rows VISIT-1 added to "Register visit" in every snapshot cell (`ComponentSnapshot`): the service and plan pills,
/// a field's label with "Needed", a dictation review row and the Saved step's next-step rows,
/// with the longest words each language gives them.
@MainActor
@Suite("Visit form rows snapshots")
struct VisitFormRowsSnapshotTests {
    @Test("The service and the plan stay whole in their pills in every language, theme, text size and width")
    func pills() async {
        await ComponentSnapshot("VisitPill")
            .state("service and plan") { _ in
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm) {
                    VisitPill(title: "Limpeza de pele profunda com extração", identifier: "snapshot.service") {}
                    VisitPill(title: "Limpeza mensal · 3 / 6", identifier: "snapshot.plan") {}
                }
            }
            .state("asks which service") { context in
                VisitPill(title: context.string("visitForm.service.ask"), identifier: "snapshot.ask") {}
            }
            .state("locked") { _ in
                VisitPill(title: "Glow facial", canChange: false, identifier: "snapshot.locked") {}
            }
            .sweep()
    }

    @Test("A field's label keeps Needed whole, also when missing")
    func fieldLabel() async {
        await ComponentSnapshot("VisitFieldLabel")
            .state("needed") { _ in VisitFieldLabel(name: "Produtos e ativos utilizados", isRequired: true) }
            .state("missing") { _ in VisitFieldLabel(name: "Áreas", isRequired: true, isMissing: true) }
            .knownIssue("مطلوب” reaches past the edge", because: SnapshotKnownCause.wrappedRightToLeft)
            .sweep()
    }

    @Test("A review row shows Use and Don't use whole")
    func reviewRow() async {
        let field = TreatmentFormField(key: "notes", name: "Observações", input: .text, role: .notes)
        await ComponentSnapshot("ReviewRow")
            .state("used") { _ in
                ReviewRow(proposal: ReviewProposal(field: field, proposed: "Pele sensível nas bochechas.",
                                                    decision: .accepted)) { _ in }
            }
            .state("not used") { _ in
                ReviewRow(proposal: ReviewProposal(field: field, proposed: "Pele sensível nas bochechas.",
                                                    decision: .dropped)) { _ in }
            }
            .sweep()
    }

    @Test("The Saved step's rows wrap between whole words")
    func savedRows() async {
        await ComponentSnapshot("SavedStepRow")
            .state("next steps") { context in
                VStack(alignment: .leading, spacing: 0) {
                    SavedStepRow(
                        title: context.string("visitForm.saved.book"), subtitle: "4 · 31",
                        state: .current(action: context.string("followUpQueue.action.book")),
                        identifier: "snapshot.book"
                    ) {}
                    SavedStepRow(
                        title: context.string("visitForm.next.aftercare"),
                        subtitle: context.string("visitForm.next.aftercare.detail"), state: .waiting,
                        identifier: "snapshot.aftercare"
                    ) {}
                    SavedStepRow(
                        title: context.string("visitForm.saved.returnBooked"),
                        state: .done(context.string("visitForm.next.aftercare.opened")), isLast: true,
                        identifier: "snapshot.done"
                    ) {}
                }
            }
            .sweep()
    }
}
