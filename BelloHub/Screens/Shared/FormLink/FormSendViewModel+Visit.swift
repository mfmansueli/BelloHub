//
//  FormSendViewModel+Visit.swift
//  BelloHub
//

import Foundation

/// The visit a link goes to (D188, H2.2) and who signs a consent (12.3).
extension FormSendViewModel {
    /// The visit the link will name: the start and her time zone.
    var chosenVisit: FormLinkVisit? {
        FormSendVisits.visit(visits.first { $0.id == visitID }, timeZoneID: timeZoneID)
    }

    /// The client is under 18 (her birth year is known): the guardian signs a consent (D17, 12.3).
    var isMinorClient: Bool {
        guard let client else { return false }
        return ConsentGuardianRules.isMinor(client.birthday, on: now(), calendar: .current) == true
    }

    /// Her visits still to come; the next one is chosen. Unreadable visits leave the link without one.
    func loadVisits(of clientID: UUID) async {
        let all = (try? await visitsReader(vault, clientID)) ?? []
        guard self.clientID == clientID else { return }
        visits = FormSendVisits.upcoming(all, now: now())
        if visitID == nil || !visits.contains(where: { $0.id == visitID }) {
            visitID = FormSendVisits.preselected(visits)?.id
        }
    }
}
