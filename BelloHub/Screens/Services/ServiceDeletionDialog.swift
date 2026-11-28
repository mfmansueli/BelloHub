//
//  ServiceDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// "Delete “Glow Facial”?" for one of her services (SET-14), with how many booked visits and waiting people use it
/// and what stays (`ServiceDeletionText`). The one dialog of the Services list, the service form and every pushed
/// service list (PICK-2), so a service is deleted with the same words wherever she is; the caller deletes through
/// `ServicesViewModel.delete`. Without the ViewModel (not read yet) the counts are unknown, and the message says it
/// could not check instead of saying none.
private struct ServiceDeletionDialog: ViewModifier {
    @Binding var service: Service?
    let anchor: ConfirmationAnchor
    let viewModel: ServicesViewModel?
    let identifier: String
    let onConfirm: (Service) -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.deletionDialog(
            $service,
            anchor: anchor,
            title: { service in
                Text(spoken: LocalizedStringResource(
                    "services.delete.title", defaultValue: "Delete “\(service.name)”?"
                ), locale: locale)
            },
            message: { service in
                ServiceDeletionText.message(
                    upcoming: viewModel?.upcomingVisitCount(for: service) ?? 0,
                    waiting: viewModel?.waitingCount(for: service) ?? 0,
                    upcomingUnknown: viewModel?.upcomingVisitsUnknown ?? true, locale: locale
                )
            },
            confirm: DeletionConfirm(title: "services.delete.confirm", identifier: identifier),
            onConfirm: onConfirm
        )
    }
}

extension View {
    /// Asks before deleting `service` (set it to present the dialog); `viewModel` gives the counts, `identifier`
    /// names the destructive button, `onConfirm` runs when she agrees. `anchor`: as
    /// `deletionDialog`'s.
    func serviceDeletionDialog(
        _ service: Binding<Service?>, anchor: ConfirmationAnchor = .control, viewModel: ServicesViewModel?,
        identifier: String, onConfirm: @escaping (Service) -> Void
    ) -> some View {
        modifier(ServiceDeletionDialog(
            service: service, anchor: anchor, viewModel: viewModel, identifier: identifier, onConfirm: onConfirm
        ))
    }
}
