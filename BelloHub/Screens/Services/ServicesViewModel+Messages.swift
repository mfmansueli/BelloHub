//
//  ServicesViewModel+Messages.swift
//  BelloHub
//

import Foundation

extension ServicesViewModel {
    // MARK: - Messages

    static var loadFailure: String {
        String(interface: LocalizedStringResource(
            "services.error.load",
            defaultValue: "Couldn't open your services. Unlock your iPhone and try again."
        ))
    }

    static var saveFailure: String {
        String(interface: LocalizedStringResource(
            "services.error.save",
            defaultValue: "Couldn't save this change. Check your iPhone's storage and try again."
        ))
    }
}
