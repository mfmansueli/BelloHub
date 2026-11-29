//
//  HeldClientsTexts.swift
//  BelloHub
//

import Foundation

/// The words about new clients who wait for the plan (D61) in her own word for the people she serves (`ClientTerm`):
/// Home's held card, Plan's caption and the 2.10 notice. One key per term, not her noun inserted into one sentence:
/// "new" agrees with the noun in most of the fourteen localizations (novos clientes / novas alunas, nouveaux clients /
/// nouveaux élèves, neue Personen / neue Patienten), and the German base word for clients is a collective that takes
/// no number. The amounts arrive formatted and isolated (`HeldNewClients.valueText`).
enum HeldClientsTexts {
    /// "2 new clients want to book".
    static func title(count: Int, term: ClientTerm) -> LocalizedStringResource {
        switch term {
        case .client:
            LocalizedStringResource("home.heldClients.title", defaultValue: "\(count) new clients want to book")
        case .patient:
            LocalizedStringResource(
                "home.heldClients.title.patient", defaultValue: "\(count) new patients want to book"
            )
        case .student:
            LocalizedStringResource(
                "home.heldClients.title.student", defaultValue: "\(count) new students want to book"
            )
        case .guest:
            LocalizedStringResource(
                "home.heldClients.title.guest", defaultValue: "\(count) new guests want to book"
            )
        }
    }

    /// The card's text: what the visits are worth, when a requested service has a price, and what the plan does.
    static func message(value: String?, term: ClientTerm) -> LocalizedStringResource {
        guard let value else { return message(term: term) }
        return switch term {
        case .client:
            LocalizedStringResource(
                "home.heldClients.message.value",
                defaultValue: """
                \(value) in visits waiting for your approval. With Bello Hub Pro, you can approve every new \
                client.
                """
            )
        case .patient:
            LocalizedStringResource(
                "home.heldClients.message.value.patient",
                defaultValue: """
                \(value) in visits waiting for your approval. With Bello Hub Pro, you can approve every new \
                patient.
                """
            )
        case .student:
            LocalizedStringResource(
                "home.heldClients.message.value.student",
                defaultValue: """
                \(value) in visits waiting for your approval. With Bello Hub Pro, you can approve every new \
                student.
                """
            )
        case .guest:
            LocalizedStringResource(
                "home.heldClients.message.value.guest",
                defaultValue: """
                \(value) in visits waiting for your approval. With Bello Hub Pro, you can approve every new \
                guest.
                """
            )
        }
    }

    private static func message(term: ClientTerm) -> LocalizedStringResource {
        switch term {
        case .client: "home.heldClients.message"
        case .patient: "home.heldClients.message.patient"
        case .student: "home.heldClients.message.student"
        case .guest: "home.heldClients.message.guest"
        }
    }

    /// Plan's caption beside the empty ring: "2 new clients waiting for approval · R$ 240".
    static func caption(count: Int, value: String?, term: ClientTerm) -> LocalizedStringResource {
        guard let value else { return caption(count: count, term: term) }
        return switch term {
        case .client:
            LocalizedStringResource(
                "plan.registrations.held", defaultValue: "\(count) new clients waiting for approval · \(value)"
            )
        case .patient:
            LocalizedStringResource(
                "plan.registrations.held.patient", defaultValue: "\(count) new patients waiting for approval · \(value)"
            )
        case .student:
            LocalizedStringResource(
                "plan.registrations.held.student", defaultValue: "\(count) new students waiting for approval · \(value)"
            )
        case .guest:
            LocalizedStringResource(
                "plan.registrations.held.guest", defaultValue: "\(count) new guests waiting for approval · \(value)"
            )
        }
    }

    private static func caption(count: Int, term: ClientTerm) -> LocalizedStringResource {
        switch term {
        case .client:
            LocalizedStringResource(
                "plan.registrations.held.noValue", defaultValue: "\(count) new clients waiting for approval"
            )
        case .patient:
            LocalizedStringResource(
                "plan.registrations.held.noValue.patient", defaultValue: "\(count) new patients waiting for approval"
            )
        case .student:
            LocalizedStringResource(
                "plan.registrations.held.noValue.student", defaultValue: "\(count) new students waiting for approval"
            )
        case .guest:
            LocalizedStringResource(
                "plan.registrations.held.noValue.guest", defaultValue: "\(count) new guests waiting for approval"
            )
        }
    }

    /// "See request" when the card opens the one request, "See requests" when it opens Alerts. The count only picks the
    /// form and no form shows it, so the English draft cannot be the catalog's words ("See requests") as check-strings
    /// asks of a literal default: the draft is kept apart for that reason.
    static func seeRequests(count: Int) -> LocalizedStringResource {
        let draft: String.LocalizationValue = "See \(count) requests"
        return LocalizedStringResource("home.heldClients.seeRequests", defaultValue: draft)
    }

    /// The 2.10 notice's title when approving a new client needs the plan.
    static func planNeededTitle(term: ClientTerm) -> LocalizedStringResource {
        switch term {
        case .client: "bookingRequest.reason.planNeeded.title"
        case .patient: "bookingRequest.reason.planNeeded.title.patient"
        case .student: "bookingRequest.reason.planNeeded.title.student"
        case .guest: "bookingRequest.reason.planNeeded.title.guest"
        }
    }

    /// The 2.10 notice's text; `name` is the person who asks, isolated by the caller.
    static func planNeededMessage(name: String, term: ClientTerm) -> LocalizedStringResource {
        switch term {
        case .client:
            LocalizedStringResource(
                "bookingRequest.reason.planNeeded.message",
                defaultValue: """
                With Bello Hub Pro you can accept \(name) and every new client. Approve opens the plan; once you \
                subscribe, it's approved.
                """
            )
        case .patient:
            LocalizedStringResource(
                "bookingRequest.reason.planNeeded.message.patient",
                defaultValue: """
                With Bello Hub Pro you can accept \(name) and every new patient. Approve opens the plan; once you \
                subscribe, it's approved.
                """
            )
        case .student:
            LocalizedStringResource(
                "bookingRequest.reason.planNeeded.message.student",
                defaultValue: """
                With Bello Hub Pro you can accept \(name) and every new student. Approve opens the plan; once you \
                subscribe, it's approved.
                """
            )
        case .guest:
            LocalizedStringResource(
                "bookingRequest.reason.planNeeded.message.guest",
                defaultValue: """
                With Bello Hub Pro you can accept \(name) and every new guest. Approve opens the plan; once you \
                subscribe, it's approved.
                """
            )
        }
    }
}
