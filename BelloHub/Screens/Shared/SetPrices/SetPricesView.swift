//
//  SetPricesView.swift
//  BelloHub
//

import SwiftUI

/// Set prices (D262, canvas `servicos-editor-2026-12` V1-V4): every switched-on service waiting for its value on one
/// screen, so she does not open one editor per service. Opened as a sheet in one line from Home's page card, Booking
/// page's services row and the Services list's first-time invitation: `.belloSheet(isPresented:) { SetPricesView() }`.
/// It reads her services and her currency from the environment; `onSaved` runs once the prices are stored, for a
/// screen that keeps its own copy of her services.
struct SetPricesView: View {
    var onSaved: () -> Void = {}

    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts
    @Environment(\.locale) private var locale

    private var formatters: Formatters {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    var body: some View {
        SetPricesContentView(
            viewModel: SetPricesViewModel(repository: vault.repository, locale: locale, toasts: toasts),
            formatters: formatters, onSaved: onSaved
        )
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    return Color.clear
        .belloSheet(isPresented: .constant(true)) { SetPricesView() }
        .environment(vault)
        .environment(ProfileService(vault: vault))
        .environment(ToastService())
}
#endif
