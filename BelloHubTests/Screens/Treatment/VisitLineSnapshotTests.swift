//
//  VisitLineSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The visit's line in each state (D163) in every snapshot cell (`ComponentSnapshot`): empty with its first options,
/// filled, repeated, needed, new and open with its list, and the bar under it.
@MainActor
@Suite("Visit line snapshots")
struct VisitLineSnapshotTests {
    @Test("A field of the line reads whole in every state, language, theme, text size and width")
    func rows() async {
        await ComponentSnapshot("VisitLineRow")
            .state("closed: empty, filled, repeated, needed") { context in
                VStack(spacing: 0) {
                    Self.row("Condição da pele", hint: "Oleosa, Seca, Mista…")
                    Self.row("Técnica", value: "Extração leve e máscara calmante")
                    Self.row(
                        "Produtos", value: "Sérum calmante, 5 ml",
                        note: context.string("visitForm.write.private"), isRepeated: true
                    )
                    Self.row("Anamnese do dia", isMissing: true, isLast: true)
                }
            }
            .state("open, new, with last time and the options") { _ in
                VisitLineRow(
                    name: "Condição da pele", isRequired: true, isNew: true, isOpen: true, isLast: true,
                    identifier: "snapshot.open", onTap: {},
                    panel: {
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            LastTimeOffer(value: "Seca e sensível", identifier: "snapshot.use") {}
                            Self.options
                        }
                    }
                )
            }
            .state("locked") { _ in
                VisitLineRow(
                    name: "Técnica", value: "Extração leve", isReadOnly: true, isLast: true,
                    identifier: "snapshot.locked", onTap: {}, panel: { EmptyView() }
                )
            }
            .state("service and plan first (D172)") { context in
                VStack(spacing: 0) {
                    VisitLineRow(
                        name: context.string("visitForm.service"), value: "Limpeza de pele profunda com extração",
                        note: "Hoje, 10:04 · agendado para 10:00", identifier: "snapshot.service", onTap: {},
                        panel: { EmptyView() }
                    )
                    VisitLineRow(
                        name: context.string("visitForm.plan.title"), value: "Limpeza mensal · 3 / 6",
                        identifier: "snapshot.plan", onTap: {}, panel: { EmptyView() }
                    )
                    VisitLineRow(
                        name: context.string("visitForm.service"), hint: context.string("visitForm.service.ask"),
                        isLast: true, identifier: "snapshot.ask", onTap: {}, panel: { EmptyView() }
                    )
                }
            }
            .sweep()
    }

    private static var options: some View {
        OptionCheckList(
            title: Text(verbatim: "Condição da pele"), options: ["Oleosa", "Seca", "Desidratada"],
            isSelected: { $0 == "Seca" }, identifier: { "snapshot.\($0)" }, onTap: { _ in }, showsTitle: false,
            isCard: false
        )
    }

    private static func row(
        _ name: String, value: String? = nil, hint: String? = nil, note: String? = nil, isMissing: Bool = false,
        isRepeated: Bool = false, isLast: Bool = false
    ) -> some View {
        VisitLineRow(
            name: name, value: value, hint: hint, note: note, isMissing: isMissing, isRepeated: isRepeated,
            isLast: isLast, identifier: "snapshot.\(name)", onTap: {}, panel: { EmptyView() }
        )
    }

    /// A record already finalized has only Save changes, full width (D172).
    @Test("The bar shows the next field, what is missing and Finalize whole")
    func bar() async {
        await ComponentSnapshot("VisitBottomBar")
            .state("next", inset: 0) { _ in Self.bar(Self.line(), next: "Observações do dia") }
            .state("missing", inset: 0) { _ in
                Self.bar(Self.line(missing: ["skin"]), next: "Anamnese do dia", missing: "Anamnese do dia")
            }
            .state("all filled", inset: 0) { _ in Self.bar(Self.line(isFull: true), next: nil) }
            .state("finalized", inset: 0) { _ in Self.bar(Self.line(isFull: true), next: nil, isFinalized: true) }
            .sweep()
    }

    private static func bar(
        _ line: VisitLine, next: String?, missing: String? = nil, isFinalized: Bool = false
    ) -> some View {
        VisitBottomBar(
            line: line, nextName: next, missingName: missing, isFinalized: isFinalized, isFinalizing: false,
            onNext: {}, onMissing: {}, onFinalize: {}
        )
    }

    private static func line(missing: Set<String> = [], isFull: Bool = false) -> VisitLine {
        let fields = [TreatmentFormField(key: "skin", name: "Pele", input: .text, role: .generic)]
        var draft = TreatmentDraft()
        if isFull {
            draft.set("Seca", for: "skin")
            draft.set("4 wk", for: TreatmentFormField.nextSessionKey)
            draft.result = .good
        }
        return VisitLine.make(VisitFormSections.split(fields, draft: draft), draft: draft, missing: missing)
    }

    @Test("Repeat, the offers and the photo tiles read whole")
    func pieces() async {
        await ComponentSnapshot("VisitFormPieces")
            .state("repeat") { context in
                VisitRepeatCard(day: context.formatters.dayMonth(TestClock.now), count: 5) {}
                    .environment(\.locale, context.locale)
            }
            .state("photo tiles") { context in
                HStack(spacing: Spacing.row) {
                    VisitPhotoTile(kind: .before, data: nil)
                    VisitPhotoTile(kind: .after, data: nil)
                }
                .environment(\.locale, context.locale)
            }
            .sweep()
    }
}
