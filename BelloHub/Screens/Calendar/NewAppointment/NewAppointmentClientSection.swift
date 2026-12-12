//
//  NewAppointmentClientSection.swift
//  BelloHub
//

import SwiftUI

/// Who the visit is for (D108, CV-NA1, CV-NA2): one Client row (with her avatar once chosen) that pushes the checked
/// list of every client, her recent clients under "Recent" and the rest under "Everyone", and "Add" in the corner
/// (MR-R5). Under the row, read in place, what is important to know about her (D126), the record fields she marks as
/// important included (D339), so she never has to repeat it in the note. A Book tap with no client says so under the
/// row (CV-NA3).
struct NewAppointmentClientSection: View {
    @Bindable var viewModel: NewAppointmentViewModel
    /// Her tags: the client search also finds a client by tag, as the Clients tab does.
    let tags: [Tag]
    let onNewClient: () -> Void

    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ChoiceLink(
                title: LocalizedStringResource("newAppointment.section.client"),
                value: viewModel.selectedClient?.name,
                identifier: "newAppointment.clientRow"
            ) {
                if let client = viewModel.selectedClient {
                    PhotoAvatar(name: client.name, ownerID: client.id, size: 36)
                }
            } destination: {
                clientList
            }
            if let important {
                Text(spoken: important, locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.md)
                    .padding(.bottom, Spacing.row)
                    .accessibilityIdentifier("newAppointment.client.important")
            }
        }
        .fieldError(
            viewModel.showsClientHint ? "newAppointment.hint.pickClient" : nil, identifier: "newAppointment.clientHint"
        )
        .belloCard(cornerRadius: Radius.tile)
        .environment(\.isOnMist, false)
        .padding(.top, Spacing.md)
    }

    // MARK: - Parts

    /// "Important to know: latex · prefers mornings", the one line of `ImportantToKnow`; nil when there is nothing.
    private var important: LocalizedStringResource? {
        guard let client = viewModel.selectedClient else { return nil }
        let formatters = CalendarSettings(profile: profile.profile).formatters(locale: locale)
        let important = ImportantToKnow(
            client, template: profile.template, professions: profile.profile?.professions ?? [],
            formatters: formatters, locale: locale
        )
        guard let line = important.line(in: locale) else { return nil }
        return LocalizedStringResource("newAppointment.client.important", defaultValue: "Important to know: \(line)")
    }

    private var clientList: some View {
        let byID = Dictionary(viewModel.clients.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let hasNobody = viewModel.hasLoaded && viewModel.choosableClients.isEmpty
        return ChoiceListView(
            title: LocalizedStringResource("clientPicker.title"),
            options: viewModel.pickerClients.map {
                ChoiceOption(id: $0.id, title: $0.name, avatarOwnerID: $0.id)
            },
            selection: .single(Binding(
                get: { viewModel.clientID },
                set: { id in if let id { viewModel.selectClient(id) } }
            )),
            idPrefix: "newAppointment.client",
            // With nobody yet the empty state offers "New client"; otherwise "Add" sits in the corner (MR-R5).
            addTitle: hasNobody ? "newAppointment.client.new" : nil,
            onAdd: hasNobody ? onNewClient : nil,
            emptyIcon: .user,
            emptyTitle: "clientPicker.empty.title",
            emptyMessage: "newAppointment.clientList.empty.message",
            isLoading: !viewModel.hasLoaded,
            errorMessage: viewModel.errorMessage,
            retry: viewModel.load,
            groups: viewModel.pickerGroups,
            matches: { option, query in
                byID[option.id].map { ClientSearch.matches($0, query: query, tags: tags) } ?? false
            }
        )
        .toolbar {
            if !hasNobody {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onNewClient) { Text("common.add") }
                        .accessibilityLabel(Text("newAppointment.client.new"))
                        .accessibilityIdentifier("newAppointment.client.newButton")
                }
            }
        }
    }
}
