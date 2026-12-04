//
//  SendQueueSettingsContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of "Messages to send": the notice switch, then one card row per kind (its switch, then its time while it
/// is on), and the rule she cannot change: never at night, never on a day off.
struct SendQueueSettingsContentView: View {
    @State private var viewModel: SendQueueSettingsViewModel
    @Environment(\.locale) private var locale

    init(viewModel: SendQueueSettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SettingsSection(title: "sendQueue.settings.section.notice") {
                    ListCard(dividerInset: Spacing.md) {
                        ToggleRow(
                            title: LocalizedStringResource(
                                "sendQueue.settings.notify", defaultValue: "Tell me when messages are waiting"
                            ).resolved(in: locale),
                            subtitle: LocalizedStringResource(
                                "sendQueue.settings.notify.subtitle",
                                defaultValue: "At most 2 a day, never on your days off, with no client names."
                            ).resolved(in: locale),
                            isOn: Binding(get: { viewModel.notifies }, set: { viewModel.setNotifies($0) }),
                            identifier: "sendQueueSettings.notifySwitch"
                        )
                    }
                }
                SettingsSection(title: "sendQueue.settings.section.kinds") {
                    ListCard(dividerInset: Spacing.md) {
                        ForEach(SendQueueSettingsViewModel.order) { kind in kindRows(kind) }
                    }
                }
                Text(LocalizedStringResource(
                    "sendQueue.settings.footer",
                    defaultValue: "Messages never come up between 9 pm and 8 am, or on your days off and vacation."
                ))
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text(LocalizedStringResource("more.row.sendQueue")))
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func kindRows(_ kind: SendQueueKind) -> some View {
        ToggleRow(
            title: kind.label.resolved(in: locale),
            isOn: Binding(get: { viewModel.isOn(kind) }, set: { viewModel.setOn(kind, $0) }),
            identifier: "sendQueueSettings.switch.\(kind.rawValue)"
        )
        if viewModel.isOn(kind) {
            switch kind.timing {
            case .afterEnd, .afterStart: hoursRow(kind)
            case .reminderHour, .clock: timeRow(kind)
            }
        }
    }

    private func timeRow(_ kind: SendQueueKind) -> some View {
        DatePicker(
            selection: Binding(get: { viewModel.time(kind) }, set: { viewModel.setTime(kind, $0) }),
            displayedComponents: .hourAndMinute
        ) {
            Text(kind == .reminder
                ? LocalizedStringResource("sendQueue.settings.eveningBefore", defaultValue: "The evening before, at")
                : LocalizedStringResource("sendQueue.settings.time", defaultValue: "At"))
                .font(Typography.body).foregroundStyle(Palette.ink)
        }
        .tint(Palette.roseText)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .accessibilityIdentifier("sendQueueSettings.time.\(kind.rawValue)")
    }

    private func hoursRow(_ kind: SendQueueKind) -> some View {
        Picker(selection: Binding(get: { viewModel.hours(kind) }, set: { viewModel.setHours(kind, $0) })) {
            ForEach(SendQueueSettingsViewModel.hourChoices, id: \.self) { hours in
                Text(kind.timing == .afterEnd
                    ? LocalizedStringResource(
                        "sendQueue.settings.hoursAfterEnd", defaultValue: "\(hours) hours after it ends"
                    )
                    : LocalizedStringResource(
                        "sendQueue.settings.hoursAfterStart", defaultValue: "\(hours) hours after it starts"
                    ))
                .tag(hours)
            }
        } label: {
            Text(LocalizedStringResource("sendQueue.settings.time")).font(Typography.body).foregroundStyle(Palette.ink)
        }
        .pickerStyle(.menu)
        .tint(Palette.roseText)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .accessibilityIdentifier("sendQueueSettings.hours.\(kind.rawValue)")
    }
}
