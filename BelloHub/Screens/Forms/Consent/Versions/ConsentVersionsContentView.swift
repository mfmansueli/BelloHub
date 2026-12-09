//
//  ConsentVersionsContentView.swift
//  BelloHub
//

import SwiftUI

/// The list of A24b: a native inset list, one section per version, newest first.
struct ConsentVersionsContentView: View {
    @State private var viewModel: ConsentVersionsViewModel
    @Environment(\.locale) private var locale

    init(viewModel: @autoclosure () -> ConsentVersionsViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        List {
            if viewModel.failed {
                Section {
                    FormNotice(
                        style: .warning, title: "consentVersions.error", actionTitle: "formSend.tryAgain",
                        actionIdentifier: "consentVersions.retry"
                    ) { viewModel.reload() }
                    .accessibilityIdentifier("consentVersions.error")
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            ForEach(viewModel.versions, id: \.version) { version in
                section(version)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Palette.bg)
        .navigationTitle(Text("consentVersions.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .accessibilityIdentifier("consentVersions.list")
    }

    private func section(_ version: CustomForm) -> some View {
        let signers = viewModel.signers(of: version.version)
        return Section {
            ForEach(signers, id: \.id) { link in row(link) }
            if signers.isEmpty, viewModel.hasLoaded {
                Text("consentVersions.none")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .listRowBackground(Palette.surface)
                    .accessibilityIdentifier("consentVersions.none.\(version.version)")
            }
        } header: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(LocalizedStringResource("consentVersions.version", defaultValue: "Version \(version.version)"))
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                Text(verbatim: summary(version, signed: signers.count))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .textCase(nil)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("consentVersions.version.\(version.version)")
        }
    }

    private func row(_ link: FormLink) -> some View {
        ListRowContent(title: Text(verbatim: viewModel.name(of: link) ?? link.title)) {
            if let answeredAt = link.answeredAt {
                Text(LocalizedStringResource(
                    "consentVersions.byLink",
                    defaultValue: "\(answeredAt.formatted(.dateTime.day().month().locale(locale))) · by link"
                ))
            }
        } badges: {
            switch viewModel.mark(of: link) {
            case .signed: StatusChip(label: "consentVersions.signed", style: StatusPalette.completed)
            case .newVersion: StatusChip(label: "consentVersions.newVersion", style: StatusPalette.pending)
            case nil: EmptyView()
            }
        }
        .listRowBackground(Palette.surface)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("consentVersions.signer.\(link.wireID)")
    }

    /// "Current · 9 Dec" or "2 Oct · 8 signatures".
    private func summary(_ version: CustomForm, signed: Int) -> String {
        let date = version.createdAt.formatted(.dateTime.day().month().locale(locale))
        if version.version == viewModel.current {
            return String(interface: LocalizedStringResource(
                "consentVersions.current", defaultValue: "Current · \(date)"
            ))
        }
        let count = String(interface: LocalizedStringResource(
            "consentVersions.signatures", defaultValue: "\(signed) signatures"
        ))
        return "\(date) · \(count)"
    }
}
