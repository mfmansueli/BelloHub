//
//  FormsProSheet.swift
//  BelloHub
//

import SwiftUI

/// What Create, Use, Edit and Send open without a plan (D121): one line of what Pro gives, the reminder that what she
/// has stays open and the health form is free, "See plans" (the Plan screen over it) and "Not now". No pressure, no
/// countdown. A plan bought from here closes both sheets, and she taps again.
struct FormsProSheet: View {
    var reason = FormsProReason.create
    @State private var showsPlans = false
    @Environment(\.dismiss) private var dismiss
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                IconTile(icon: .document, tint: .peach)
                Text(reason.title)
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("formsPro.body")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.lg)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            SheetHeader(title: "formsPro.sheetTitle", closeLabel: "common.close", closeIdentifier: "formsPro.close") {
                dismiss()
            }
            .background(Palette.bg)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { actions.motionBar() }
        .background(Palette.bg)
        // Full height: at the accessibility sizes a half sheet hid the title and the line behind the two buttons.
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .belloSheet(isPresented: $showsPlans) { PaywallSheet(mode: .plan) }
        .onChange(of: subscription?.hasActivePlan ?? false) { _, active in
            if active { dismiss() }
        }
    }

    private var actions: some View {
        VStack(spacing: Spacing.xs) {
            Button { showsPlans = true } label: { Text("formsPro.seePlans") }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("formsPro.seePlans")
            Button { dismiss() } label: { Text("formsPro.notNow") }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("formsPro.notNow")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }
}
