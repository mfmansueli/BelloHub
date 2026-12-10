//
//  BeforeVisitCareCard.swift
//  BelloHub
//

import SwiftUI

/// "Before you start" (forms plan P8, canvas F13, F15a, F15b; D246, D247): what may be missing before a visit, each
/// with its step, on the appointment and in Register visit. The health form when the client has none or it is due
/// for an update ("Ask by link"); her consent the service suggests first, then her other consents not signed or
/// signed in a version that asks again ("Sign here" hands the iPhone to the client, "Send" opens the client's chat
/// with the link). What is up to date does not show. A suggestion only: nothing here stops the visit (D16), and it
/// says nothing about the client's health, only what her records hold. No chips (F13).
struct BeforeVisitCareCard: View {
    let care: BeforeVisitCare
    let client: Client
    /// In the business time zone, for the dates in the rows.
    let formatters: Formatters
    /// "visitForm" or "appointment": the identifiers' prefix.
    let identifierPrefix: String
    /// False on the appointment, whose "Before you start" already says the health form with its own step.
    var showsHealth = true
    /// Called once client mode handed back with something kept, so the screen reads the consents again.
    var onSigned: () -> Void = {}

    @State private var signHere: ClientModeRequest?
    @State private var sending: BeforeVisitSend?
    @State private var showsPro = false
    @Environment(FormsService.self) private var forms: FormsService?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.locale) private var locale

    /// What "Send" opens: the consent's link, or the health form's.
    private enum BeforeVisitSend: Identifiable {
        case consent(UUID)
        case health

        var id: String {
            switch self {
            case .consent(let formID): formID.uuidString
            case .health: "health"
            }
        }
    }

    private var showsHealthRow: Bool { showsHealth && care.health.needsAction }

    private var consents: [BeforeVisitCare.Consent] { care.actionable }

    var body: some View {
        if showsHealthRow || !consents.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                    if showsHealthRow { healthRow }
                    ForEach(consents) { consent in consentRow(consent) }
                }
                FooterNote(text: "beforeVisit.care.note", icon: .info)
                    .padding(.horizontal, Spacing.xs)
            }
            .clientMode($signHere) { saved in if saved { onSigned() } }
            .belloSheet(item: $sending) { send in sheet(send) }
            .belloSheet(isPresented: $showsPro) { FormsProSheet() }
            // A container, so the buttons inside keep their own identifiers.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("\(identifierPrefix).care")
        }
    }

    // MARK: - Rows

    private var healthRow: some View {
        row(
            title: Text("clientRecord.documents.healthForm"), detail: healthDetail, icon: .shield,
            identifier: "\(identifierPrefix).care.health"
        ) {
            if case .update = care.health {
                // F15a, D252: the client confirms or changes her last answers on this iPhone.
                Button { updateHere() } label: { Text("beforeVisit.health.updateHere") }
                .buttonStyle(.belloCompactSecondary)
                .accessibilityHint(Text("visitForm.signHere.hint"))
                .accessibilityIdentifier("\(identifierPrefix).care.health.updateHere")
            }
            Button { sending = .health } label: {
                Label { Text("beforeVisit.health.ask") } icon: { Image(icon: .send) }
            }
            .buttonStyle(.belloCompactSecondary)
            .accessibilityIdentifier("\(identifierPrefix).care.health.send")
        }
    }

    private var healthDetail: Text {
        switch care.health {
        case .missing: Text("beforeVisit.health.missing")
        case .update(let answeredAt), .current(let answeredAt):
            Text(spoken: LocalizedStringResource(
                "beforeVisit.health.update",
                defaultValue: "Answered on \(formatters.shortDate(answeredAt)). Time to ask for an update."
            ), locale: locale)
        }
    }

    private func consentRow(_ consent: BeforeVisitCare.Consent) -> some View {
        let title = consent.form.title
        let id = consent.form.formID.uuidString
        return row(
            title: Text(verbatim: title), detail: detail(of: consent), icon: .signature,
            identifier: "\(identifierPrefix).care.consent.\(id)"
        ) {
            Button { open(consent.form) } label: { Text("beforeVisit.signHere") }
            .buttonStyle(.belloCompactSecondary)
            .accessibilityLabel(Text(verbatim: SpokenLabel.clean(LocalizedStringResource(
                "beforeVisit.signHere.label", defaultValue: "Sign here: \(title)"
            ).resolved(in: locale))))
            .accessibilityHint(Text("visitForm.signHere.hint"))
            .accessibilityIdentifier("\(identifierPrefix).signHere.\(id)")
            Button { sending = .consent(consent.form.formID) } label: {
                Label { Text("beforeVisit.send") } icon: { Image(icon: .send) }
            }
            .buttonStyle(.belloCompactSecondary)
            .accessibilityLabel(Text(verbatim: SpokenLabel.clean(LocalizedStringResource(
                "beforeVisit.send.label", defaultValue: "Send: \(title)"
            ).resolved(in: locale))))
            .accessibilityIdentifier("\(identifierPrefix).care.send.\(id)")
        }
    }

    private func detail(of consent: BeforeVisitCare.Consent) -> Text {
        switch consent.state {
        case .newVersion(let version, let signedAt):
            Text(spoken: LocalizedStringResource(
                "beforeVisit.consent.newVersion",
                defaultValue: "Signed version \(version) on \(formatters.shortDate(signedAt)). The text changed."
            ), locale: locale)
        case .unsigned, .signed:
            Text(consent.isSuggested ? "beforeVisit.consent.suggested" : "beforeVisit.consent.unsigned")
        }
    }

    /// One row: the tile, the title and what is missing, read as one element, with its buttons under it.
    private func row(
        title: Text, detail: Text, icon: Icon, identifier: String, @ViewBuilder buttons: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListRowContent(title: title) {
                IconTile(icon: icon, area: .forms)
            } details: {
                detail
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)
            FittingRow(fillsWidth: true) { buttons() }
                .padding(.leading, IconTile.side + Spacing.row)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Actions

    /// D242: like Send, signing here needs Pro; without it the plan opens.
    private func open(_ form: CustomForm) {
        guard forms?.currentAccess.canSend ?? false else {
            showsPro = true
            return
        }
        signHere = ClientModeRequest(clientID: client.id, clientName: client.name, form: form)
    }

    /// D252: the health form in client mode, with the client's last answers in place. Free, like the health form.
    private func updateHere() {
        guard let vault, let links else { return }
        let localization = AppLocalization(locale: locale)
        let source = HealthUpdateSource(vault: vault, links: links)
        Task {
            guard let snapshot = await source.read(
                clientID: client.id, professions: profile?.profile?.professions ?? [], localization: localization
            ), let health = ClientModeHealth.make(
                snapshot,
                title: LocalizedStringResource("formSend.choice.health").resolved(in: locale),
                noneLabel: LocalizedStringResource("health.answer.none").resolved(in: locale), now: Date()
            ) else { return }
            signHere = ClientModeRequest(clientID: client.id, clientName: client.name, health: health)
        }
    }

    @ViewBuilder
    private func sheet(_ send: BeforeVisitSend) -> some View {
        switch send {
        case .consent(let formID):
            FormSendSheet(clientID: client.id, formID: formID, purpose: .signature)
        case .health:
            FormSendSheet(clientID: client.id, healthChosen: true) { _, _, _ in EmptyView() }
        }
    }
}
