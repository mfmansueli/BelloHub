//
//  FormSendViewModel+Errors.swift
//  BelloHub
//

import Foundation

/// What a refused link means for her, as a notice with a way out or as one line.
extension FormSendViewModel {
    static func problem(for error: FormLinkError) -> Problem {
        switch error {
        case .server(.unreachable): .offline
        case .server(.notPublishedYet): .pageNotOnline
        case .noHealthForm: .noHealthForm
        default: .other(text(for: error))
        }
    }

    static func text(for error: FormLinkError) -> String {
        switch error {
        case .needsPro:
            String(interface: LocalizedStringResource("formSend.error.needsPro"))
        case .formUnavailable:
            String(interface: LocalizedStringResource("formSend.error.formUnavailable"))
        case .noHealthForm:
            String(interface: LocalizedStringResource("formSend.error.noHealthForm"))
        case .vaultUnavailable:
            String(interface: LocalizedStringResource("formSend.error.load"))
        case .needsChanges:
            String(interface: LocalizedStringResource("formSend.error.needsChanges"))
        case .server(.unreachable):
            String(interface: LocalizedStringResource("formSend.error.offline"))
        case .server(.notPublishedYet):
            // The page opens on her booking site, which needs her inbox key published (D132).
            String(interface: LocalizedStringResource("formSend.error.notPublished"))
        case .server(.busy):
            String(interface: LocalizedStringResource("inbox.error.busy"))
        case .server(.rejected):
            // The server refused what the link carries: trying again sends the same thing, so say what to do instead.
            String(interface: LocalizedStringResource("formSend.error.refused"))
        case .server:
            String(interface: LocalizedStringResource("formSend.error.failed"))
        }
    }
}

extension FormSendViewModel {
    /// Back from fixing what was missing (her booking page, the health form): she can try again.
    func problemMayBeFixed() {
        problem = nil
        Task { await reloadChoices(preferredID: selectedID) }
    }
}
