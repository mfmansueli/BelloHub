//
//  ClientMergeConflictsView.swift
//  BelloHub
//

import SwiftUI

/// "Choose what to keep" (CLI-03), pushed in the merge sheet when the two profiles have different values for the same
/// field (name, phone, e-mail, birthday). Each conflict is a native inline picker between the two values, the kept
/// profile's chosen at first; everything else of both profiles is kept without asking.
struct ClientMergeConflictsView: View {
    @Bindable var viewModel: ClientMergeViewModel
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile

    var body: some View {
        Form {
            Section {
                ScreenIntro("clientMerge.conflicts.intro")
                    .listRowBackground(Color.clear)
                    .accessibilityIdentifier("clientMerge.conflicts.intro")
            }
            ForEach(viewModel.conflicts) { field in
                Section {
                    Picker(selection: choice(field)) {
                        if let kept = viewModel.kept {
                            Text(verbatim: value(field, of: kept)).tag(false)
                                .accessibilityIdentifier("clientMerge.conflict.\(field.rawValue).kept")
                        }
                        if let other = viewModel.chosen {
                            Text(verbatim: value(field, of: other)).tag(true)
                                .accessibilityIdentifier("clientMerge.conflict.\(field.rawValue).merged")
                        }
                    } label: {
                        Text(field.title.localized(in: locale))
                    }
                    .pickerStyle(.inline)
                    // The section header already names the field.
                    .labelsHidden()
                    .listRowBackground(Palette.surface)
                } header: {
                    Text(field.title.localized(in: locale))
                        .font(Typography.metaStrong)
                        .foregroundStyle(Palette.ink2)
                        .textCase(nil)
                }
            }
            Section {
                Button(role: .destructive) {
                    if let other = viewModel.chosen { viewModel.merge(other) }
                } label: {
                    Text("clientMerge.confirm")
                }
                .disabled(viewModel.isMerging)
                .accessibilityIdentifier("clientMerge.conflicts.mergeButton")
            } footer: {
                // Level 3 (D125): the merge cannot be undone, so a quiet footer was too easy to miss.
                InlineNotice(style: .warning, title: "clientMerge.conflicts.footer")
                    .padding(.top, Spacing.sm)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.bg)
        .navigationTitle(Text("clientMerge.conflicts.title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("clientMerge.conflicts")
    }

    private func choice(_ field: ClientMergeField) -> Binding<Bool> {
        Binding(get: { viewModel.takesMerged(field) }, set: { viewModel.choose(field, fromMerged: $0) })
    }

    /// The value as she reads it on the client's profile.
    private func value(_ field: ClientMergeField, of client: Client) -> String {
        switch field {
        case .name: client.name
        case .phone: client.phoneE164.map(BidiIsolate.wrapLeftToRight) ?? ""
        case .email: client.email.map(BidiIsolate.wrapLeftToRight) ?? ""
        case .birthday: client.birthday.map { formatters.birthday($0) } ?? ""
        }
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: profile.profile?.currencyCode ?? "USD")
    }
}
