//
//  VisitFormRowsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The rows VISIT-1 added to "Register visit" in every snapshot cell (`ComponentSnapshot`): the top card's service and
/// plan rows with "Change", a field's label with "Needed", a dictation review card and the Saved step's next-step rows,
/// with the longest words each language gives them.
@MainActor
@Suite("Visit form rows snapshots")
struct VisitFormRowsSnapshotTests {
    @Test("The top card's rows keep Change whole in every language, theme, text size and width")
    func changeRows() async {
        await ComponentSnapshot("VisitChangeRow")
            .state("service with its booking") { context in
                ListCard(dividerInset: Spacing.md) {
                    VisitChangeRow(
                        icon: .scissors, area: .rest, title: "Limpeza de pele profunda com extração",
                        subtitle: "\(context.string("calendar.today")), 16:00 · "
                            + context.string("visitForm.when.chooseBooking"),
                        identifier: "snapshot.service"
                    ) {}
                    VisitChangeRow(icon: .layers, area: .clients, title: "Limpeza mensal", subtitle: "3 / 6",
                                   identifier: "snapshot.plan") {}
                }
            }
            .state("asks which service") { context in
                VisitChangeRow(icon: .scissors, area: .rest, title: context.string("visitForm.service.ask"),
                               subtitle: "\(context.string("calendar.today")) · 16:00", isUnset: true,
                               identifier: "snapshot.ask") {}
            }
            .state("locked") { _ in
                VisitChangeRow(icon: .scissors, area: .rest, title: "Glow facial", subtitle: nil, canChange: false,
                               identifier: "snapshot.locked") {}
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

    @Test("A review card shows Use and Don't use whole")
    func reviewCard() async {
        let field = TreatmentFormField(key: "notes", name: "Observações", input: .text, role: .notes)
        await ComponentSnapshot("ReviewCard")
            .state("used") { _ in
                ReviewCard(proposal: ReviewProposal(field: field, proposed: "Pele sensível nas bochechas.",
                                                    decision: .accepted)) { _ in }
            }
            .state("not used") { _ in
                ReviewCard(proposal: ReviewProposal(field: field, proposed: "Pele sensível nas bochechas.",
                                                    decision: .dropped)) { _ in }
            }
            .sweep()
    }

    @Test("The Saved step's rows wrap between whole words")
    func savedRows() async {
        await ComponentSnapshot("SavedStepRow")
            .state("next steps") { context in
                ListCard(dividerInset: Spacing.md) {
                    SavedStepRow(
                        icon: .chat, area: .messages,
                        title: Text(verbatim: context.string("visitForm.next.aftercare")),
                        subtitle: Text(verbatim: context.string("visitForm.next.aftercare.detail")),
                        identifier: "snapshot.aftercare"
                    ) {}
                    SavedStepRow(icon: .bell, area: .messages, title: Text(verbatim: "Maria Aparecida"),
                                 identifier: "snapshot.remind", isDone: true) {}
                }
            }
            .sweep()
    }
}
