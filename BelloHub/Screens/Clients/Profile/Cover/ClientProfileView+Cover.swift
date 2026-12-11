//
//  ClientProfileView+Cover.swift
//  BelloHub
//

import SwiftUI

// MARK: - The cover (C1 to C8)

extension ClientProfileView {
    /// No photo: the page is the mist in her colors. With one, the mist is only behind an empty part (E1).
    func showsMist(_ snapshot: ClientProfileSnapshot) -> Bool {
        isPartEmpty || photos?.hasPhoto(snapshot.client.id) != true
    }

    func pageMist(_ snapshot: ClientProfileSnapshot) -> AvatarPalette {
        .pair(for: snapshot.client.id.uuidString)
    }

    func cover(_ snapshot: ClientProfileSnapshot, now: Date) -> some View {
        ClientCover(
            client: snapshot.client,
            line: ClientCoverLine.make(snapshot: snapshot, visits: viewModel.visitsSoFar),
            suggestedReturn: step(snapshot).primary == .book ? viewModel.suggestedReturn : nil,
            chips: viewModel.chips, formatters: formatters, now: now, topInset: coverReach,
            onEdit: { onOpen(.edit(clientID: snapshot.client.id)) }, onOpenLast: openLast
        )
    }

    private func openLast(_ last: BeforeVisitSummary.LastTime) {
        switch last {
        case .written(let visit): openVisit(visit)
        case .unwritten(let booking): onVisitFlow(viewModel.pendingRecordRequest(for: booking))
        }
    }

    func coverActions(_ snapshot: ClientProfileSnapshot) -> some View {
        ClientCoverActions(
            step: step(snapshot),
            phone: viewModel.canCall ? snapshot.client.phoneE164.map(PhoneFormatter.plain) : nil, perform: perform
        )
    }

    /// Two notices at most (decision 10, `CoverNoticeOrder`): the allergies, then the health form's step, what is new,
    /// or a photo she sent, in that order; the others wait their turn.
    @ViewBuilder
    func coverNotices(_ snapshot: ClientProfileSnapshot, now: Date) -> some View {
        let care = ImportantToKnow(
            allergies: snapshot.client.allergies, sensitivities: snapshot.client.sensitivities, note: nil
        )
        let news = ClientNews.line(news)
        let second = CoverNoticeOrder.second(
            showsHealthForm: onHealthFormStep != nil, hasNews: news != nil,
            hasPhotoOffer: mailbox?.photoOffer(for: snapshot.client.id) != nil
        )
        if !care.isEmpty || second == .news {
            ClientCoverNotices(
                important: care, news: second == .news ? news : nil, formatters: formatters, now: now,
                onOpenAbout: { viewModel.section = .info }, onOpenNews: openNews
            )
        }
        if second == .healthForm, let onHealthFormStep { healthFormStep(snapshot, onDone: onHealthFormStep) }
        if second == .photo { photoOfferLine(snapshot) }
    }

    /// D177: the client sent a photo while she already had one. Quiet, under the notices; it leaves once answered.
    @ViewBuilder
    private func photoOfferLine(_ snapshot: ClientProfileSnapshot) -> some View {
        if let mailbox, let offer = mailbox.photoOffer(for: snapshot.client.id) {
            ClientPhotoOfferLine(
                offer: offer, name: snapshot.client.name, onUse: { usePhotoOffer(offer.id) },
                onDismiss: { mailbox.dismissPhotoOffer(id: offer.id) }
            )
        }
    }

    /// The cover changes in place, so VoiceOver hears it, as when she picks a photo herself (`AvatarPhotoPicker`).
    private func usePhotoOffer(_ id: String) {
        Task {
            if let failure = await mailbox?.usePhotoOffer(id: id) {
                toasts?.show(failure.message, kind: .problem)
            } else {
                toasts?.announce(
                    String(interface: LocalizedStringResource("toast.avatarPhoto.saved", defaultValue: "Photo saved")),
                    haptic: true
                )
            }
        }
    }

    /// The bar once the cover has left the screen (C8, D175): her small photo, her name and her allergy in coral, as on
    /// the register screen, and Register. A touch on her name opens About.
    @ToolbarContentBuilder
    func coverBar(_ snapshot: ClientProfileSnapshot) -> some ToolbarContent {
        if !isCoverVisible {
            ToolbarItem(placement: .principal) {
                ClientBarHeader(
                    client: snapshot.client, alert: careAlert(snapshot), identifier: "clientRecord.navClient",
                    hint: "clientRecord.navClient.hint"
                ) { viewModel.section = .info }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button { perform(.register) } label: { Image(icon: .register) }
                    .accessibilityLabel(Text("clientRecord.register"))
                    .accessibilityIdentifier("clientRecord.bar.registerButton")
            }
        }
    }

    private func careAlert(_ snapshot: ClientProfileSnapshot) -> String? {
        ImportantToKnow(
            allergies: snapshot.client.allergies, sensitivities: snapshot.client.sensitivities, note: nil
        ).alert(in: locale)
    }

    func step(_ snapshot: ClientProfileSnapshot) -> ClientRecordNextStep {
        ClientRecordNextStep.make(
            snapshot: snapshot, hasRecordedVisits: !viewModel.timeline.visits.isEmpty,
            hasBookingLink: bookingSetup?.setup.slug != nil
        )
    }

    private func perform(_ action: ClientCoverAction) {
        let clientID = viewModel.clientID
        switch action {
        case .book: onAgendaSheet(.newAppointment(clientID: clientID, startsAt: nil))
        case .register: onVisitFlow(viewModel.newVisitRequest)
        case .message(let appointmentID?): onAgendaSheet(.message(appointmentID: appointmentID))
        case .message: onAgendaSheet(.clientMessage(.init(clientID: clientID, kind: .general)))
        case .call: viewModel.call()
        }
    }
}
