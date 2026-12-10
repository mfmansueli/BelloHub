//
//  ClientModeFooter.swift
//  BelloHub
//

import SwiftUI

/// The bottom of a client mode screen: its one main button (Continue, Sign, Hand back) and, under it, Back or a line
/// that says what is missing. Floats over the page like the client's page and the visit.
struct ClientModeFooter<Below: View>: View {
    let title: LocalizedStringKey
    let identifier: String
    var isEnabled = true
    var isBusy = false
    let action: () -> Void
    @ViewBuilder var below: Below

    var body: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                Button(action: action) { Text(title).frame(maxWidth: .infinity) }
                    .buttonStyle(.belloPrimary)
                    .disabled(!isEnabled || isBusy)
                    .buttonLoading(isBusy)
                    .accessibilityIdentifier(identifier)
                below
            }
        }
    }
}

extension ClientModeFooter where Below == EmptyView {
    init(
        title: LocalizedStringKey, identifier: String, isEnabled: Bool = true, isBusy: Bool = false,
        action: @escaping () -> Void
    ) {
        self.init(title: title, identifier: identifier, isEnabled: isEnabled, isBusy: isBusy, action: action) {
            EmptyView()
        }
    }
}
