//
//  AppointmentActionsSection.swift
//  BelloHub
//

import SwiftUI

/// The buttons of a visit's detail, laid out as `AppointmentActionRules` says: one main button, a row of tiles and the
/// text links under them. It decides nothing: it draws the layout it is given, reports the tap, and asks "Register
/// the visit now?" when the screen says so after Mark completed.
struct AppointmentActionsSection: View {
    let layout: AppointmentActionLayout
    let isWorking: Bool
    @Binding var offersToRegister: Bool
    let onRegisterNow: () -> Void
    let onAction: (AppointmentAction) -> Void

    var body: some View {
        VStack(spacing: Spacing.md) {
            if let primary = layout.primary {
                Button { onAction(primary) } label: {
                    Label { Text(title(of: primary)) } icon: { Image(icon: icon(of: primary)) }
                }
                .buttonStyle(.belloPrimary)
                .disabled(isWorking)
                .accessibilityIdentifier("appointment.\(primary.rawValue)Button")
                // Asked from the main button: a Mark completed tile is gone once the visit is completed, and this
                // button stays in place and now reads Register visit, the step the question offers.
                .anchoredConfirmation(Text("appointment.register.title"), isPresented: $offersToRegister) {
                    Button(action: onRegisterNow) { Text("appointment.register.now") }
                        .accessibilityIdentifier("appointment.registerNowButton")
                    Button(role: .cancel) {} label: { Text("appointment.register.later") }
                        .accessibilityIdentifier("appointment.registerLaterButton")
                } message: {
                    Text("appointment.register.message")
                }
            }
            if !layout.quick.isEmpty { quickTiles }
            if !layout.secondary.isEmpty { secondaryLinks }
        }
    }

    private var quickTiles: some View {
        FittingRow(fillsWidth: true) {
            ForEach(layout.quick, id: \.self) { action in
                Button { onAction(action) } label: {
                    VStack(spacing: Spacing.xs) {
                        Image(icon: icon(of: action)).iconFont(18, weight: .medium)
                        Text(title(of: action)).font(Typography.metaStrong).multilineTextAlignment(.center)
                    }
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, minHeight: 64)
                    .padding(.vertical, Spacing.sm)
                    .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                }
                .disabled(isWorking)
                .accessibilityIdentifier("appointment.\(action.rawValue)Button")
            }
        }
    }

    /// No-show and cancel are the first step of a destructive action (their sheets confirm): the destructive level.
    /// The rest are light actions: links.
    private var secondaryLinks: some View {
        FlowLayout(spacing: Spacing.md, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
            ForEach(layout.secondary, id: \.self) { action in
                let isDestructive = [.noShow, .cancel].contains(action)
                Button(role: isDestructive ? .destructive : nil) { onAction(action) } label: { Text(title(of: action)) }
                .buttonStyle(isDestructive ? .belloDestructive : .belloLink)
                .accessibilityIdentifier("appointment.\(action.rawValue)Button")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func title(of action: AppointmentAction) -> LocalizedStringKey {
        Self.titles[action] ?? "appointment.action.message"
    }

    private func icon(of action: AppointmentAction) -> Icon {
        Self.icons[action] ?? .chat
    }

    // Tables rather than switches, so adding an action stays one line each (SwiftLint's complexity limit).
    private static let titles: [AppointmentAction: LocalizedStringKey] = [
        .beforeYouStart: "appointment.action.beforeYouStart", .complete: "appointment.action.complete",
        .message: "appointment.action.message", .runningLate: "appointment.action.runningLate",
        .reschedule: "appointment.action.reschedule", .noShow: "appointment.action.noShow",
        .cancel: "appointment.action.cancel", .registerVisit: "clientRecord.register",
        .continueRecord: "visitDetail.draft.continue", .openRecord: "visitForm.saved.open",
        .bookAgain: "appointment.action.bookAgain", .undoComplete: "appointment.action.undoComplete",
        .undoNoShow: "appointment.action.undoNoShow", .undoCancel: "appointment.action.undoCancel"
    ]

    private static let icons: [AppointmentAction: Icon] = [
        .beforeYouStart: .sparkle, .complete: .check, .message: .chat, .runningLate: .clock, .reschedule: .calendar,
        .noShow: .alert, .cancel: .close, .registerVisit: .compose, .continueRecord: .compose, .openRecord: .document,
        .bookAgain: .calendar, .undoComplete: .history, .undoNoShow: .history, .undoCancel: .history
    ]
}
