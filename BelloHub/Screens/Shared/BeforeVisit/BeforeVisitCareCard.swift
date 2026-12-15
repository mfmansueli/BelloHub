//
//  BeforeVisitCareCard.swift
//  BelloHub
//

import SwiftUI

/// "Before you start" (F13, CV-AN1-AN4, CV-NT4; forms plan P8, D246, D247): one card on the appointment and in
/// Register visit. On top, what to read about the client (`BeforeVisitAbout`: important to know, the note for this
/// visit, the last time); then only what may be missing, each with its steps side by side (#16): the health form
/// (`BeforeVisitCardRules.HealthSteps`), her consent the service suggests first, then her other consents not signed or
/// signed in a version that asks again ("Sign here" hands the iPhone to the client, "Send" opens the one Send sheet
/// with the link, I12), and the checks (`BeforeVisitChecks`). What is done leaves; with nothing missing a calm line
/// says so (CV-AN3). The screen's own rows (the reminder) follow in `extra`. A suggestion only: nothing here stops
/// the visit (D16), and it says nothing about the client's health, only what her records hold. No chips (F13).
struct BeforeVisitCareCard<Extra: View>: View {
    let care: BeforeVisitCare
    let client: Client
    /// In the business time zone, for the dates in the rows.
    let formatters: Formatters
    /// "visitForm" or "appointment": the identifiers' prefix.
    let identifierPrefix: String
    var showsHealth = true
    /// Called once client mode handed back with something kept, so the screen reads the consents again.
    var onSigned: () -> Void = {}
    /// What to read about the client first; nil where the screen shows it elsewhere.
    var about: BeforeVisitAbout?
    var checks: [BeforeVisitCheck] = []
    /// The service's name, for the checks' words.
    var serviceName = ""
    var onRecordCheck: (ClientHealthStart) -> Void = { _ in }
    /// The calm line when nothing is missing (CV-AN3); off where the card hides with nothing to do.
    var showsUpToDate = false
    /// The screen's own rows in `extra` have something to say, so the card shows for them alone.
    var hasExtra = false
    /// The section's heading over the card ("Before you start"); it shows and hides with the card, so a visit with
    /// nothing to say has no heading with nothing under it.
    var title: LocalizedStringKey?
    @ViewBuilder var extra: Extra

    @State private var signHere: ClientModeRequest?
    @State private var sending: BeforeVisitSend?
    @State private var showsPro = false
    @Environment(FormsService.self) private var forms: FormsService?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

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

    private var healthSteps: BeforeVisitCardRules.HealthSteps? {
        BeforeVisitCardRules.healthSteps(care.health, showsHealth: showsHealth)
    }

    private var consents: [BeforeVisitCare.Consent] { care.actionable }

    private var isUpToDate: Bool {
        showsUpToDate && BeforeVisitCardRules.isUpToDate(care: care, checks: checks, showsHealth: showsHealth)
    }

    private var showsCard: Bool {
        !(about?.isEmpty ?? true) || isUpToDate
            || BeforeVisitCardRules.asksSomething(care: care, checks: checks, showsHealth: showsHealth)
            || hasExtra
    }

    var body: some View {
        if showsCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                if let title { SectionHeader(title, placement: .inline) }
                card
            }
            .clientMode($signHere) { saved in if saved { onSigned() } }
            .belloSheet(item: $sending) { send in sheet(send) }
            .belloSheet(isPresented: $showsPro) { FormsProSheet() }
            // A container, so the buttons inside keep their own identifiers.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("\(identifierPrefix).care")
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                if let about {
                    BeforeVisitAboutParts(about: about, formatters: formatters, identifierPrefix: identifierPrefix)
                }
                if let healthSteps { healthRow(healthSteps) }
                ForEach(consents) { consent in consentRow(consent) }
                ForEach(checks) { check in
                    BeforeVisitCheckRow(
                        check: check, serviceName: serviceName, formatters: formatters, now: about?.now ?? Date(),
                        identifierPrefix: identifierPrefix, onRecord: onRecordCheck
                    )
                }
                if isUpToDate { upToDateRow }
                extra
            }
            FooterNote(text: "beforeVisit.footer", icon: .info)
                .padding(.horizontal, Spacing.xs)
        }
    }

    // MARK: - Rows

    private func healthRow(_ steps: BeforeVisitCardRules.HealthSteps) -> some View {
        row(
            title: Text("clientRecord.documents.healthForm"), detail: healthDetail, icon: .shield,
            identifier: "\(identifierPrefix).care.health"
        ) {
            // CV-AN1, CV-AN2: by link first, then here on her iPhone; each says where it happens (#19).
            Button { sending = .health } label: {
                Label {
                    Text(steps == .sendOrFillHere ? "beforeVisit.send" : "beforeVisit.health.ask")
                } icon: { Image(icon: .send) }
            }
            .buttonStyle(.belloCompactSecondary)
            .accessibilityIdentifier("\(identifierPrefix).care.health.send")
            // F15a, D252: the client fills it in, or confirms or changes her last answers, on this iPhone.
            Button { fillHere() } label: {
                Label {
                    Text(steps == .sendOrFillHere ? "clientMode.fillHere" : "beforeVisit.health.updateHere")
                } icon: { Image(icon: .iPhone) }
            }
            .buttonStyle(.belloCompactSecondary)
            .accessibilityHint(Text("visitForm.signHere.hint"))
            .accessibilityIdentifier("\(identifierPrefix).care.health.updateHere")
        }
    }

    private var healthDetail: Text {
        switch care.health {
        case .missing: Text("beforeVisit.health.notAnswered")
        case .update(let answeredAt), .current(let answeredAt):
            Text(spoken: LocalizedStringResource(
                "beforeVisit.health.timeToUpdate",
                defaultValue: "Answered on \(formatters.shortDate(answeredAt)). Time to update it."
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
            Button { open(consent.form) } label: {
                Label { Text("beforeVisit.signHere") } icon: { Image(icon: .iPhone) }
            }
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
        case .newVersion(let version, _):
            Text(spoken: LocalizedStringResource(
                "beforeVisit.consent.textChanged",
                defaultValue: "Signed version \(version). The text has changed since."
            ), locale: locale)
        case .unsigned, .signed:
            Text(consent.isSuggested ? "beforeVisit.consent.suggestedUnsigned" : "beforeVisit.consent.unsigned")
        }
    }

    private var lineLayout: AnyLayout { BeforeVisitLineLayout.line(typeSize) }

    private var upToDateRow: some View {
        lineLayout {
            Image(icon: .check)
                .iconFont(15, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .iconFrame(width: IconTile.side)
                .accessibilityHidden(true)
            Text("beforeVisit.upToDate")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("\(identifierPrefix).care.upToDate")
    }

    /// One row: the tile, the title and what is missing, read as one element, with its steps under it: side by side
    /// while they fit (#16), one under the other only when a label would not (`steps`).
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
            steps(buttons)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The two steps, small and side by side (CV-AN2, F15a, FD-63): under the words while they fit there, else from the
    /// card's edge under the tile, and one under the other only when even that is too narrow. At the accessibility
    /// sizes the tile sits above, so they take the whole width and a long label ("Hier unterschreiben") never breaks
    /// inside a word. The regular control size even in the visit form, drawn at the glove size: there the steps kept
    /// their large words and stacked as four full-width buttons, where the board draws the appointment's small pair
    /// (CV-NT4: the same card everywhere); they stay 44 pt to the touch.
    private func steps(@ViewBuilder _ buttons: () -> some View) -> some View {
        let inset = BeforeVisitLineLayout.stepsInset(typeSize)
        // A `FittingRow` in each try, not an HStack: an HStack shares its width equally between the two flexible
        // buttons, so the longer label broke ("Hier unterschreibe|n") while the pair fitted.
        return ViewThatFits(in: .horizontal) {
            FittingRow { buttons() }.padding(.leading, inset)
            FittingRow { buttons() }
            FittingRow { buttons() }.padding(.leading, inset)
        }
        .controlSize(.regular)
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

    /// D252: the health form in client mode, with the client's last answers in place when she has some. Free, like
    /// the health form.
    private func fillHere() {
        guard let vault, let links else { return }
        Task {
            signHere = await ClientModeHealthStart.request(
                clientID: client.id, clientName: client.name, source: HealthUpdateSource(vault: vault, links: links),
                professions: profile?.profile?.professions ?? [], locale: locale
            )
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
