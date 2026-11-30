//
//  ClientDocumentsSection.swift
//  BelloHub
//

import SwiftUI

/// "Documents" (D128): everything on paper or sent, in one place, with Health and consents joined in.
///
/// - Forms and answers: the links still waiting (FORMS-B), the health forms the client sent or she filled in, the
///   answers to her own forms (FORMS-C), and when the health form should be asked again. "Send form" ends the list.
/// - Consents: her records of papers signed in person (D55, D60), paper health forms included. Add or open one here.
/// - Patch tests: record one or open one to change it.
/// - Photos and export: who may see her photos (a signed photo consent allows only the ones she shares), how many are
///   marked for her portfolio, and "Export record".
///
/// The sheets and the review rule belong to `ClientHealthViewModel`, the same owner as the Health screen, which stays
/// for a form's answers and for the other ways in (Before you start, Alerts).
struct ClientDocumentsSection: View {
    let snapshot: ClientProfileSnapshot
    let timeline: ClientTimeline
    let formatters: Formatters
    /// Health forms arrived and not opened yet: their rows say "To see".
    var newFormIDs: Set<UUID> = []
    var links: [ClientFormLinkStatus] = []
    var answers: [ClientFormAnswerLine] = []
    /// A health form's answers on the Health screen (CLI-08).
    let onOpenForm: (UUID) -> Void
    let onSendForm: () -> Void
    let onExport: () -> Void
    /// FORMS-B and FORMS-C; nil leaves the rows read-only until they land.
    var onOpenLink: ((String) -> Void)?
    var onOpenAnswer: ((UUID) -> Void)?
    /// A sheet saved something: the record reads the vault again.
    var onChange: () -> Void = {}

    @State private var health: ClientHealthViewModel
    @Environment(\.locale) private var locale

    init(
        snapshot: ClientProfileSnapshot, timeline: ClientTimeline, formatters: Formatters,
        health: @autoclosure () -> ClientHealthViewModel, newFormIDs: Set<UUID> = [],
        links: [ClientFormLinkStatus] = [], answers: [ClientFormAnswerLine] = [],
        onOpenForm: @escaping (UUID) -> Void, onSendForm: @escaping () -> Void, onExport: @escaping () -> Void,
        onOpenLink: ((String) -> Void)? = nil, onOpenAnswer: ((UUID) -> Void)? = nil,
        onChange: @escaping () -> Void = {}
    ) {
        self.snapshot = snapshot
        self.timeline = timeline
        self.formatters = formatters
        _health = State(initialValue: health())
        self.newFormIDs = newFormIDs
        self.links = links
        self.answers = answers
        self.onOpenForm = onOpenForm
        self.onSendForm = onSendForm
        self.onExport = onExport
        self.onOpenLink = onOpenLink
        self.onOpenAnswer = onOpenAnswer
        self.onChange = onChange
    }

    var body: some View {
        @Bindable var model = health
        VStack(alignment: .leading, spacing: 0) {
            sectionTitle("clientRecord.documents.forms")
            forms
            sectionTitle("clientRecord.documents.consents")
            consents
            sectionTitle("clientRecord.documents.patchTests")
            patchTests
            sectionTitle("clientRecord.documents.photosExport")
            photosAndExport
            FooterNote(text: "clientRecord.documents.own.private", icon: .lock)
                .padding(.top, Spacing.sm)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.documents")
        .task { await health.load() }
        .belloSheet(item: $model.patchSheet, onDismiss: sheetClosed) { sheet in PatchTestSheet(viewModel: sheet) }
        .belloSheet(item: $model.consentSheet, onDismiss: sheetClosed) { sheet in
            ConsentRecordSheet(viewModel: sheet)
        }
    }

    // MARK: - Sections

    private var forms: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                ForEach(links) { link in linkRow(link) }
                ForEach(snapshot.forms) { form in formRow(form) }
                ForEach(answers) { answer in answerRow(answer) }
                Button(action: onSendForm) { AddRowLabel(title: "clientRecord.documents.sendForm") }
                    .buttonStyle(.plain)
                    .padding(.horizontal, Spacing.md)
                    .accessibilityIdentifier("clientRecord.documents.sendForm")
            }
            if health.reviewStatus != nil {
                HealthReviewLine(months: health.reviewMonths, status: health.reviewStatus, formatters: formatters)
                    .padding(.horizontal, Spacing.xs)
            }
        }
    }

    private var consents: some View {
        ListCard(dividerInset: Spacing.md) {
            ForEach(health.consents) { consent in
                ConsentRecordRow(record: consent, formatters: formatters,
                                 identifier: "clientRecord.documents.consent.\(consent.id.uuidString)",
                                 action: { health.open(consent) })
            }
            Button { health.startConsent() } label: { AddRowLabel(title: "health.consent.add") }
                .buttonStyle(.plain)
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("clientRecord.documents.addConsent")
        }
    }

    private var patchTests: some View {
        ListCard(dividerInset: Spacing.md) {
            ForEach(health.patchTests.sorted { $0.testedAt > $1.testedAt }) { test in
                PatchTestRow(patchTest: test, formatters: formatters,
                             identifier: "clientRecord.documents.patchTest.\(test.id.uuidString)",
                             action: { health.open(test) })
            }
            Button { health.startPatchTest() } label: { AddRowLabel(title: "health.patch.record") }
                .buttonStyle(.plain)
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("clientRecord.documents.recordPatchTest")
        }
    }

    private var photosAndExport: some View {
        ListCard(dividerInset: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("clientRecord.documents.photos").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(hasPhotoConsent
                     ? "clientRecord.documents.sharing.consented" : "clientRecord.documents.sharing.private")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: photoCounts)
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("clientRecord.documents.sharingCard")
            Button(action: onExport) {
                ListRowContent(title: Text("clientProfile.record.export"), accessories: [.chevron]) {
                    Text("clientRecord.documents.export.detail")
                } badges: {
                    EmptyView()
                }
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("clientRecord.documents.export")
        }
    }

    // MARK: - Rows

    private func formRow(_ form: HealthForm) -> some View {
        Button { onOpenForm(form.id) } label: {
            // The chips under the text, never beside it (ROW-1).
            ListRowContent(title: Text("clientRecord.documents.healthForm"), accessories: [.chevron]) {
                Text(spoken: formDetail(form), locale: locale)
            } badges: {
                if newFormIDs.contains(form.id) {
                    StatusChip(label: "clientRecord.timeline.toSee", style: StatusPalette.attention)
                }
                if form.signedAt != nil {
                    StatusChip(label: "health.consent.status.signed", style: StatusPalette.confirmed)
                } else {
                    StatusChip(label: "health.consent.status.notSigned", style: StatusPalette.pending)
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientRecord.documents.healthForm.openHint"))
        .accessibilityIdentifier("clientRecord.documents.form.\(form.id.uuidString)")
    }

    private func linkRow(_ link: ClientFormLinkStatus) -> some View {
        let state: LocalizedStringResource = link.isShared ? "clientRecord.link.shared" : "clientRecord.link.created"
        let waiting = LocalizedStringResource("clientRecord.timeline.link.noAnswer").resolved(in: locale)
        return Button { onOpenLink?(link.id) } label: {
            ListRowContent(title: Text(verbatim: link.formTitle), accessories: onOpenLink == nil ? [] : [.chevron]) {
                Text(verbatim: "\(state.resolved(in: locale)) · \(waiting)")
            } badges: {
                EmptyView()
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(onOpenLink == nil)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientRecord.documents.link.\(link.id)")
    }

    private func answerRow(_ answer: ClientFormAnswerLine) -> some View {
        let version = answer.version
        let detail = LocalizedStringResource("clientRecord.timeline.version", defaultValue: "Version \(version)")
            .resolved(in: locale)
        return Button { onOpenAnswer?(answer.id) } label: {
            ListRowContent(title: Text(verbatim: answer.formTitle), accessories: [.chevron]) {
                Text(verbatim: "\(formatters.shortDate(answer.at)) · \(detail)")
            } badges: {
                if !answer.isReviewed {
                    StatusChip(label: "clientRecord.timeline.toReview", style: StatusPalette.attention)
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(onOpenAnswer == nil)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientRecord.documents.answer.\(answer.id.uuidString)")
    }

    // MARK: - Words

    private var photos: [Photo] { timeline.visits.flatMap(\.photos) + timeline.unlinkedPhotos }

    private var hasPhotoConsent: Bool { PhotoConsentRules.latestPhotoConsent(health.consents) != nil }

    /// "Shared: 2 · Private: 5 · Portfolio: 1": the counts that used to fill two cards, on one line.
    private var photoCounts: String {
        let shared = photos.filter { $0.visibility == .shareWithClient }.count
        let privateCount = photos.filter { $0.visibility == .professionalOnly }.count
        let portfolio = photos.filter { $0.visibility == .portfolio }.count
        return LocalizedStringResource(
            "clientRecord.documents.photoCounts",
            defaultValue: "Shared: \(shared) · Private: \(privateCount) · Portfolio: \(portfolio)"
        ).resolved(in: locale)
    }

    private func formDetail(_ form: HealthForm) -> String {
        let who: LocalizedStringResource = form.filledBy == .client
            ? "clientRecord.documents.healthForm.byClient" : "clientRecord.documents.healthForm.byYou"
        guard let signedAt = form.signedAt else { return who.resolved(in: locale) }
        return "\(formatters.shortDate(signedAt)) · \(who.resolved(in: locale))"
    }

    private func sectionTitle(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(Typography.section)
            .foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, Spacing.section)
            .padding(.bottom, Spacing.row)
    }

    private func sheetClosed() {
        health.reload()
        onChange()
    }
}
