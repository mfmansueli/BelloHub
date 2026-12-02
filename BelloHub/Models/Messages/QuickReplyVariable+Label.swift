//
//  QuickReplyVariable+Label.swift
//  BelloHub
//

import Foundation

extension QuickReplyVariable {
    /// The word in her language ("Nome"), from the labels the app already uses for the same thing. Each is different
    /// from the others in every language and holds no brace, so what she reads (`QuickReplyWords`) always leads back
    /// to one token.
    var label: LocalizedStringResource {
        switch self {
        case .name: "clientForm.name"
        case .service: "newAppointment.section.service"
        case .date: "scheduling.time.date"
        case .time: "scheduling.time.time"
        case .link: "readiness.link"
        case .address: "workplace.row.title"
        case .business: "account.field.businessName"
        case .aftercare: "onb.service.aftercare"
        }
    }

    func label(in locale: Locale) -> String {
        label.resolved(in: locale)
    }
}
