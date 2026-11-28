//
//  ClosingHoursReviewSheet.swift
//  BelloHub
//

import SwiftUI

/// SET-06: before a change to her hours that leaves booked visits outside them is saved, the visits it leaves out.
/// Each can be moved (Reschedule, which tells the client), and then she saves her new hours (the visits that are left
/// stay booked, as a visit she books outside her hours by hand does) or cancels and keeps her hours as they were.
/// Nothing is cancelled from here: cancelling a visit is the visit's own decision, with its own message.
struct ClosingHoursReviewSheet: View {
    let viewModel: AvailabilityViewModel
    let formatters: Formatters

    @State private var agendaSheet: AgendaSheet?
    @State private var isSaving = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private var visits: [Appointment] { viewModel.pendingChange?.visits ?? [] }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("availability.review.message")
                        .font(Typography.body).foregroundStyle(Palette.ink2)
                        .listRowBackground(Color.clear)
                        .listRowInsets(
                            EdgeInsets(top: 0, leading: Spacing.sm, bottom: Spacing.sm, trailing: Spacing.sm)
                        )
                }
                Section {
                    ForEach(visits) { visit in row(visit) }
                    if visits.isEmpty {
                        Text("availability.review.empty")
                            .font(Typography.meta).foregroundStyle(Palette.sageText)
                            .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                            .listRowBackground(Palette.surface)
                            .accessibilityIdentifier("availability.review.empty")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Palette.bg)
            .navigationTitle(Text("availability.review.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .accessibilityIdentifier("availability.review.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) { saveButton }
        }
        // A failed save keeps the sheet open, so its problem toast is drawn on the sheet, not under it.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
        .agendaSheet(item: $agendaSheet)
        .onChange(of: agendaSheet) { _, sheet in
            // Back from Reschedule: the visit she moved leaves the list when it now fits her new hours.
            if sheet == nil { Task { await viewModel.refreshPendingVisits() } }
        }
    }

    // MARK: - Parts

    private func row(_ visit: Appointment) -> some View {
        // The row's layout (ROW-1): the text, then its action under it, never a column squeezing the name.
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: viewModel.clientName(of: visit))
                    .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(verbatim: detail(of: visit)).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            Button { agendaSheet = .reschedule(appointmentID: visit.id) } label: {
                Text("availability.review.move")
            }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier("availability.review.move.\(visit.id.uuidString)")
        }
        .padding(.vertical, Spacing.xs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: 56)
        .listRowBackground(Palette.surface)
        // A container of its own, so the row's id does not cover the Move button's (found by the UI test).
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("availability.review.visit.\(visit.id.uuidString)")
    }

    private func detail(of visit: Appointment) -> String {
        [formatters.weekdayDayMonth(visit.startsAt), formatters.time(visit.startsAt), visit.serviceName]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var saveButton: some View {
        Button {
            isSaving = true
            Task {
                // Closes only when the hours were saved; a failure stays here with its problem toast (S13).
                let saved = await viewModel.confirmPendingChange()
                isSaving = false
                if saved { dismiss() }
            }
        } label: {
            Text("availability.review.save")
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(isSaving)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("availability.review.saveButton")
    }
}
