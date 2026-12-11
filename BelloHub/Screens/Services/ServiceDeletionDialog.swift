//
//  ServiceDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// "Delete “Glow Facial”?" for one of her services (SET-14), with how many booked visits and waiting people use it
/// and what stays (`ServiceDeletionText`). The one dialog of the Services list, the service form and every pushed
/// service list (PICK-2), so a service is deleted with the same words wherever she is; the caller deletes through
/// `ServicesViewModel.delete`. Without the ViewModel (not read yet) the counts are unknown, and the message says it
/// could not check instead of saying none. Where the caller can switch the service off, a switched-on service with
/// booked visits ahead also offers "Switch off instead" (E16): it keeps those visits as they are and changes nothing
/// else.
private struct ServiceDeletionDialog: ViewModifier {
    @Binding var service: Service?
    let anchor: ConfirmationAnchor
    let viewModel: ServicesViewModel?
    let identifier: String
    let onSwitchOff: ((Service) -> Void)?
    let onConfirm: (Service) -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.anchoredConfirmation(
            service.map(title) ?? Text(verbatim: ""), item: $service, anchor: anchor
        ) { service in
            Button(role: .destructive) { onConfirm(service) } label: { Text("services.delete.confirm") }
                .accessibilityIdentifier(identifier)
            if let onSwitchOff, service.isActive, (viewModel?.upcomingVisitCount(for: service) ?? 0) > 0 {
                Button { onSwitchOff(service) } label: { Text("services.delete.switchOff") }
                    .accessibilityIdentifier("\(identifier).switchOff")
            }
            Button(role: .cancel) {} label: { Text("common.cancel") }
                .accessibilityIdentifier("deletionDialog.cancelButton")
        } message: { service in
            ServiceDeletionText.message(
                upcoming: viewModel?.upcomingVisitCount(for: service) ?? 0,
                waiting: viewModel?.waitingCount(for: service) ?? 0,
                upcomingUnknown: viewModel?.upcomingVisitsUnknown ?? true, locale: locale
            )
        }
    }

    private func title(_ service: Service) -> Text {
        Text(spoken: LocalizedStringResource(
            "services.delete.title", defaultValue: "Delete “\(service.name)”?"
        ), locale: locale)
    }
}

extension View {
    /// Asks before deleting `service` (set it to present the dialog); `viewModel` gives the counts, `identifier`
    /// names the destructive button, `onConfirm` runs when she agrees. `onSwitchOff` adds "Switch off instead"
    /// (`<identifier>.switchOff`) for a service that is on. `anchor`: as `deletionDialog`'s.
    func serviceDeletionDialog(
        _ service: Binding<Service?>, anchor: ConfirmationAnchor = .control, viewModel: ServicesViewModel?,
        identifier: String, onSwitchOff: ((Service) -> Void)? = nil, onConfirm: @escaping (Service) -> Void
    ) -> some View {
        modifier(ServiceDeletionDialog(
            service: service, anchor: anchor, viewModel: viewModel, identifier: identifier, onSwitchOff: onSwitchOff,
            onConfirm: onConfirm
        ))
    }
}
