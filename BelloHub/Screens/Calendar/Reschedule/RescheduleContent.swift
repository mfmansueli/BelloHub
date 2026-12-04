//
//  RescheduleContent.swift
//  BelloHub
//

import SwiftUI

/// The body of the Reschedule sheet: the visit, the day and time to move it to and the confirmation. Moving the visit
/// keeps its length; once the move is stored the done screen offers the client's message (`AgendaSheet.message`)
/// first, then Done (WORK-22: no switch that only revealed a later button, and no "WhatsApp" promise without a number).
/// A time that is taken scrolls her back to the times instead of a dead button.
struct RescheduleContent: View {
    @State private var viewModel: RescheduleViewModel
    private let settings: CalendarSettings

    @State private var agendaSheet: AgendaSheet?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy

    init(viewModel: RescheduleViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.phase {
                case .loading: loading
                case .notFound: notFound
                case .closed: closed
                case .choosing: choosing
                case .moved(let moved): movedView(moved)
                }
            }
            .background(Palette.bg)
            .navigationTitle(Text("reschedule.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("reschedule.closeButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .task { await viewModel.loadAsync() }
            .agendaSheet(item: $agendaSheet)
        }
        .presentationDetents([.large])
    }

    // MARK: - Phases

    private var loading: some View {
        VStack(spacing: Spacing.row) {
            Skeleton(height: 88, cornerRadius: Radius.card)
            Skeleton(height: 44)
            Skeleton(height: 44)
        }
        .padding(Spacing.gutter)
        .frame(maxHeight: .infinity, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("scheduling.loading"))
        .accessibilityIdentifier("reschedule.loading")
    }

    private var closed: some View {
        // D125: it explains why the screen has nothing to choose, so a status line, not a card.
        StatusLine(text: Text("reschedule.closed"), icon: .lock)
            .accessibilityIdentifier("reschedule.closed")
            .padding(Spacing.gutter)
            .frame(maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var notFound: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "scheduling.tryAgain") { viewModel.load() }
                .accessibilityIdentifier("reschedule.error")
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
        } else {
            EmptyState(icon: .calendar, title: "reschedule.notFound.title", message: "reschedule.notFound.message")
                .accessibilityIdentifier("reschedule.notFound")
                .centeredOnScreen()
        }
    }

    private static let timeAnchor = "reschedule.timeSection"

    private var choosing: some View {
        ScrollViewReader { proxy in
            ScrollView {
                choosingContent
            }
            .safeAreaInset(edge: .bottom) { confirmBar(proxy).motionBar() }
        }
    }

    private var choosingContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let appointment = viewModel.appointment { visitCard(appointment) }
            SectionHeader(title: "reschedule.section.day").id(Self.timeAnchor)
            SchedulingTimeSection(
                idPrefix: "reschedule", formatters: formatters, day: viewModel.day, start: viewModel.start,
                slots: viewModel.slots, moreSlots: viewModel.moreSlots,
                offeredDays: viewModel.offeredDays.map(\.day), onSelectDay: viewModel.selectDay,
                onSelectStart: viewModel.selectStart, onSelectMinutes: viewModel.selectTime
            )
            warningsSection
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.bottom, Spacing.lg)
    }

    private func movedView(_ moved: Appointment) -> some View {
        VStack(spacing: Spacing.md) {
            Spacer(minLength: Spacing.lg)
            SuccessSeal(size: 72).announcesScreen("reschedule.done.title")
            Text("reschedule.done.title")
                .font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("reschedule.done")
            Text(verbatim: formatters.dateTime(moved.startsAt))
                .font(Typography.body).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("reschedule.done.time")
            Button { agendaSheet = .message(appointmentID: moved.id) } label: {
                Text(spoken: LocalizedStringResource(
                    "messageClient.title", defaultValue: "Message \(firstName)"
                ), locale: locale)
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("reschedule.done.messageButton")
            Button { dismiss() } label: { Text("appointment.done") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("reschedule.done.backButton")
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.gutter)
        .frame(maxHeight: .infinity)
    }

    // MARK: - Parts

    private func visitCard(_ appointment: Appointment) -> some View {
        HStack(spacing: Spacing.row) {
            PhotoAvatar(name: viewModel.client?.name ?? "", ownerID: appointment.clientID, size: 48)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: viewModel.client?.name ?? "")
                    .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(
                    verbatim: "\(appointment.serviceName) · " + formatters.duration(minutes: appointment.totalMinutes),
                    spokenAs: [appointment.serviceName, formatters.spokenDuration(minutes: appointment.totalMinutes)],
                    locale: locale
                )
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("reschedule.service")
                Text(
                    spoken: LocalizedStringResource(
                        "reschedule.now", defaultValue: "Now: \(formatters.dateTime(appointment.startsAt))"
                    ), locale: locale
                )
                .font(Typography.footnoteStrong).foregroundStyle(Palette.neutralText)
                .padding(.horizontal, Spacing.row).padding(.vertical, Spacing.xs)
                .background(Palette.neutralWash, in: Capsule())
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .padding(.top, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("reschedule.visit")
    }

    @ViewBuilder
    private var warningsSection: some View {
        let text = SchedulingWarningText(
            clientName: viewModel.client?.name ?? "", serviceName: viewModel.appointment?.serviceName ?? "",
            neighbourName: { _ in nil }, catalog: nil, formatters: formatters
        )
        let entries = text.entries(for: viewModel.warnings)
        if !entries.isEmpty {
            SchedulingWarningsView(entries: entries, idPrefix: "reschedule").padding(.top, Spacing.md)
        }
    }

    private var firstName: String {
        let name = viewModel.client?.name ?? ""
        return name.split(separator: " ").first.map(String.init) ?? name
    }

    private func confirmBar(_ proxy: ScrollViewProxy) -> some View {
        VStack(spacing: Spacing.sm) {
            if let message = viewModel.saveErrorMessage {
                ErrorNotice(message: message).accessibilityIdentifier("reschedule.saveError")
            }
            Button {
                if viewModel.hasOccupiedTime {
                    // Taken: back to the times, as New appointment does, instead of a button that does nothing.
                    withAnimation(MotionChange.animation(.settle, policy: policy)) {
                        proxy.scrollTo(Self.timeAnchor, anchor: .top)
                    }
                } else {
                    Task { await viewModel.confirmAsync() }
                }
            } label: {
                if viewModel.hasOccupiedTime {
                    Text("newAppointment.chooseAnother")
                } else {
                    Text(viewModel.hasScheduleConflict ? "reschedule.confirmAnyway" : "reschedule.confirm")
                }
            }
            .buttonStyle(.belloPrimary)
            .buttonLoading(viewModel.isSaving)
            // canConfirm is false while saving; the loading button already ignores taps, so it is not greyed out too.
            .disabled(
                !viewModel.isSaving && !viewModel.hasOccupiedTime && (!viewModel.canConfirm || !viewModel.changesTime)
            )
            .accessibilityIdentifier("reschedule.confirmButton")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }
}
